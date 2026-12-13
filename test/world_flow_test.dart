import 'package:go_router/go_router.dart';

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

class _Cat implements CatalogSource {
  @override
  Future<Catalog> load() async => Catalog.fromJson(
    jsonDecode(File('assets/catalog/catalog.json').readAsStringSync())
        as Map<String, Object?>,
  );
}

class _NoNotif implements SessionNotifier {
  @override
  Future<void> cancelSessionEnd() async {}
  @override
  Future<void> init() async {}
  @override
  Future<void> requestPermission() async {}
  @override
  Future<void> scheduleSessionEnd({
    required DateTime at,
    required String title,
    required String body,
  }) async {}
}

void main() {
  testWidgets('Kasaba: build → pop → result → building; give up → ruined', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(
      // The town as designed (a new town would start shuffled).
      {
        'ui.locale': 'tr',
        'game.themeId': 'town',
        'focus.fullscreen': false,
        'world.layout.town': '{}',
      },
    );
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    var now = DateTime(2026, 12, 4, 9);

    Future<void> settle([int rounds = 5, int ms = 300]) async {
      for (var i = 0; i < rounds; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(Duration(milliseconds: ms));
      }
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          catalogSourceProvider.overrideWithValue(_Cat()),
          sessionNotifierProvider.overrideWithValue(_NoNotif()),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const StudyMateApp(),
      ),
    );
    // The scene appears once its sprites are decoded (real async work).
    final label = find.bySemanticsLabel('Kasaba Kur: 0 / 16 kazanıldı');
    for (var i = 0; i < 40 && label.evaluate().isEmpty; i++) {
      await settle(5);
    }

    expect(find.text('🏡 Kasaba Kur'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Kasaba Kur: 0 / 16 kazanıldı'),
      findsOneWidget,
    );

    // A full focus session builds the house.
    await tester.tap(find.text('Başlat'));
    await settle(2);
    expect(find.text('Duraklat'), findsOneWidget);
    now = now.add(const Duration(minutes: 26));
    await settle(3, 1000);
    // The pop animation plays first, then the result sheet opens.
    await settle(4, 500);
    expect(find.text('Seans tamamlandı!'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Kasaba Kur: 1 / 16 kazanıldı'),
      findsOneWidget,
    );
    await tester.tap(find.text('Tamam'));
    await settle(2);

    // The building sheet in the world tab knows about it.
    // The edit button opens straight into arranging; just look here.
    GoRouter.of(tester.element(find.byTooltip('Dünyamı düzenle').last))
        .push('/world');
    await settle(3);
    await tester.tap(warnIfMissed: false, find.bySemanticsLabel('Ev'));
    await settle(2);
    expect(find.text('1 kez inşa edildi'), findsOneWidget);
    expect(find.text('Bunun için 25 dk çalıştın'), findsOneWidget);
    expect(find.text('Sıradaki inşaat'), findsOneWidget);
    await tester.binding.handlePopRoute(); // close the sheet
    await settle(2);

    // The town starts as a meadow: the bakery is not on the map until it
    // is chosen; the builder offers it for coins.
    expect(find.bySemanticsLabel('Fırın'), findsNothing);
    await tester.tap(find.text('Kasabayı kur'));
    await settle(2);
    expect(find.text('Bir şey seç, sonra bir kareye dokun'), findsOneWidget);
    await tester.tap(find.text('🪙 50'));
    await settle(2);
    expect(find.text('Açmak için seç: 50 coin'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(2);
    await tester.tap(find.text('Bitti'));
    await settle(2);

    // Giving up after the grace period ruins the house.
    await tester.binding.handlePopRoute(); // back to the focus screen
    await settle(2);
    for (final m in tester.stateList<ScaffoldMessengerState>(
      find.byType(ScaffoldMessenger),
    )) {
      m.removeCurrentSnackBar();
    }
    await settle(1);
    await tester.tap(
      find.text('Odaklanmaya başla').evaluate().isEmpty
          ? find.text('Başlat')
          : find.text('Odaklanmaya başla'),
    );
    await settle(2);
    // A friend's poke may be showing over the buttons: clear it first.
    for (final m in tester.stateList<ScaffoldMessengerState>(
      find.byType(ScaffoldMessenger),
    )) {
      m.removeCurrentSnackBar();
    }
    await settle(1);
    // After a focus the next phase is a break: skip it, then start focus.
    if (find.byTooltip('Molayı geç').evaluate().isNotEmpty) {
      await tester.tap(find.byTooltip('Molayı geç'));
      await settle(3);
      if (find.text('Tamam').evaluate().isNotEmpty) {
        await tester.tap(find.text('Tamam'));
        await settle(2);
      }
      await tester.tap(find.text('Başlat'));
      await settle(2);
    }
    now = now.add(const Duration(minutes: 3));
    await tester.tap(find.byTooltip('Vazgeç').first);
    await settle(2);
    await tester.tap(find.text('Vazgeç').last); // confirm in the dialog
    await settle(3);
    expect(find.text('Son eklediğin biraz yıprandı'), findsOneWidget);
    await tester.tap(find.text('Tamam'));
    await settle(2);

    // The edit button opens straight into arranging; just look here.
    GoRouter.of(tester.element(find.byTooltip('Dünyamı düzenle').last))
        .push('/world');
    await settle(3);
    await tester.tap(warnIfMissed: false, find.bySemanticsLabel('Ev'));
    await settle(2);
    expect(
      find.text('Biraz harap oldu. Sonraki seansla onarılır.'),
      findsOneWidget,
    );
    await tester.binding.handlePopRoute();
    await settle(2);

    // Building: lay a road with the ground tool; it is saved in the plan.
    await tester.tap(find.text('Kasabayı kur'));
    await settle(2);
    await tester.tap(find.text('Zemin'));
    await settle(1);
    await tester.tap(find.text('Yol'));
    await settle(1);
    expect(
      find.text('Karelere dokunarak boya, tekrar dokununca silinir'),
      findsNothing,
    );
    await tester.tap(find.text('Bitti'));
    await settle(2);
    final plan = jsonDecode(prefs.getString('world.plan.town')!) as Map;
    expect((plan['items'] as Map).keys, contains('town.house'));

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (themeId, title, first, locked, lockedText) in [
    (
      'space_station',
      '🚀 Uzay İstasyonu',
      'Ana Modül',
      'Roket',
      '60 dk çalışınca ya da 50 coin ile açılır',
    ),
    (
      'aquarium',
      '🐠 Akvaryum',
      'Japon Balığı',
      'Tropikal Balık',
      '60 dk çalışınca ya da 50 coin ile açılır',
    ),
    (
      'zoo',
      '🦁 Hayvanat Bahçesi',
      'Tavşan',
      'Penguen',
      '60 dk çalışınca ya da 50 coin ile açılır',
    ),
  ]) {
    testWidgets('$title: build in a free world, tap items', (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      SharedPreferences.setMockInitialValues({
        'ui.locale': 'tr',
        'game.themeId': themeId,
        'focus.fullscreen': false,
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      var now = DateTime(2026, 12, 4, 9);

      Future<void> settle([int rounds = 5, int ms = 300]) async {
        for (var i = 0; i < rounds; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(Duration(milliseconds: ms));
        }
      }

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            databaseProvider.overrideWithValue(db),
            catalogSourceProvider.overrideWithValue(_Cat()),
            sessionNotifierProvider.overrideWithValue(_NoNotif()),
            clockProvider.overrideWithValue(() => now),
          ],
          child: const StudyMateApp(),
        ),
      );
      await settle(30);
      expect(find.text(title), findsOneWidget);

      await tester.tap(find.text('Başlat'));
      await settle(2);
      now = now.add(const Duration(minutes: 26));
      await settle(3, 1000);
      await settle(4, 500);
      expect(find.text('Seans tamamlandı!'), findsOneWidget);
      await tester.tap(find.text('Tamam'));
      await settle(2);

      // Free-roaming worlds offer no edit button; just look here.
      expect(find.byTooltip('Dünyamı düzenle'), findsNothing);
      GoRouter.of(tester.element(find.text('Başlat').last)).push('/world');
      // Many sprites to decode (the aquarium has a dozen swimming fish).
      await settle(80);
      // Through the screen-reader action: items move, and may be panned away.
      tester.semantics.tap(find.semantics.byLabel(first));
      await settle(2);
      expect(find.text('1 kez inşa edildi'), findsOneWidget);
      await tester.tapAt(const Offset(20, 120));
      await settle(2);

      tester.semantics.tap(find.semantics.byLabel(locked));
      await settle(2);
      expect(find.text(lockedText), findsOneWidget);
      await tester.tapAt(const Offset(20, 120));
      await settle(2);

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      semantics.dispose();
    });
  }
}
