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
import 'package:study_mate/features/timer/application/focus_sound.dart';
import 'package:study_mate/features/timer/application/strict_mode.dart';
import 'package:study_mate/features/timer/data/notification_service.dart';
import 'package:study_mate/features/timer/presentation/focus_mode_screen.dart';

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
  group('StrictRules', () {
    final left = DateTime(2026, 1, 1, 9);
    test('a quick look away is allowed, a long one breaks the session', () {
      expect(StrictRules.broke(leftAt: left, backAt: left.add(const Duration(seconds: 10)), graceSeconds: 15),
          isFalse);
      expect(StrictRules.broke(leftAt: left, backAt: left.add(const Duration(seconds: 16)), graceSeconds: 15),
          isTrue);
    });
    test('locking the phone is not leaving', () {
      expect(
          StrictRules.broke(
              leftAt: left,
              backAt: left.add(const Duration(minutes: 10)),
              graceSeconds: 5,
              lockedAt: left.add(const Duration(milliseconds: 200))),
          isFalse);
      // …but a lock long before this departure does not excuse it.
      expect(
          StrictRules.broke(
              leftAt: left,
              backAt: left.add(const Duration(minutes: 10)),
              graceSeconds: 5,
              lockedAt: left.subtract(const Duration(minutes: 30))),
          isTrue);
    });
  });

  test('every focus sound has a file, and each world has its own', () {
    for (final s in FocusSound.values) {
      final a = s.assetIn(SceneType.isoGrid);
      if (s == FocusSound.off) {
        expect(a, isNull);
      } else {
        expect(File(a!).existsSync(), isTrue, reason: a);
      }
    }
    for (final t in SceneType.values) {
      expect(File(FocusSound.world.assetIn(t)!).existsSync(), isTrue);
    }
  });

  testWidgets('focus goes full screen; minimise, return, and the end closes it', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'ui.locale': 'tr', 'game.themeId': 'fruit_garden'});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    var now = DateTime(2026, 12, 4, 9);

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
    await settle(40);

    await tester.tap(find.text('Başlat'));
    await settle(4);
    expect(find.byType(FocusModeScreen), findsOneWidget);
    expect(find.text('Büyüyor: Elma'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);

    // The speaker opens the sound picker; the choice is remembered.
    await tester.tap(find.byTooltip('Odak sesi'));
    await settle(2);
    await tester.tap(find.text('Lo-fi ritimler'));
    await settle(2);
    expect(prefs.getString('focus.sound'), 'lofi');
    Navigator.of(tester.element(find.text('Lo-fi ritimler'))).pop();
    await settle(2);

    // Minimise to the world; a button brings focus mode back.
    await tester.tap(find.byTooltip('Dünyamı göster'));
    await settle(3);
    expect(find.byType(FocusModeScreen), findsNothing);
    await tester.tap(find.byTooltip('Odağa dön'));
    await settle(3);
    expect(find.byType(FocusModeScreen), findsOneWidget);

    // Giving up from full screen: the dialog shows, "keep going" stays.
    await tester.tap(find.text('Vazgeç'));
    await settle(3);
    expect(find.text('Bu seanstan vazgeçilsin mi?'), findsOneWidget);
    await tester.tap(find.text('Devam edeyim'));
    await settle(3);
    expect(find.byType(FocusModeScreen), findsOneWidget);

    // An iOS-style back swipe (to the right) closes full screen too.
    await tester.dragFrom(const Offset(5, 400), const Offset(250, 0));
    await settle(3);
    expect(find.byType(FocusModeScreen), findsNothing);
    await tester.tap(find.byTooltip('Odağa dön'));
    await settle(3);

    // Time passes: the session completes and focus mode closes by itself.
    now = now.add(const Duration(minutes: 26));
    await settle(6, 1000);
    expect(find.byType(FocusModeScreen), findsNothing);
    expect(find.text('Seans tamamlandı!'), findsOneWidget);
  });
}
