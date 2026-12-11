import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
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
import 'package:study_mate/features/stats/domain/stats.dart';
import 'package:study_mate/features/timer/data/notification_service.dart';

class _Cat implements CatalogSource {
  @override
  Future<Catalog> load() async => Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync())
          as Map<String, Object?>);
}

class _NoNotif implements SessionNotifier {
  @override
  Future<void> cancelSessionEnd() async {}
  @override
  Future<void> init() async {}
  @override
  Future<void> requestPermission() async {}
  @override
  Future<void> scheduleSessionEnd(
      {required DateTime at, required String title, required String body}) async {}
}

void main() {
  final catalog = Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync())
          as Map<String, Object?>);

  test('Seasons is retired: kept in the catalog, not offered', () {
    expect(catalog.themeById('seasons'), isNotNull, reason: 'old data still resolves');
    expect(catalog.themeById('seasons')!.hidden, isTrue);
    expect(catalog.visibleThemes.map((t) => t.id), isNot(contains('seasons')));
    expect(catalog.visibleThemes, hasLength(5));
  });

  test('Meyve Bahçesi is retired too: its people move to the World Tour', () {
    expect(catalog.themeById('fruit_garden')!.hidden, isTrue);
    expect(catalog.visibleThemes.map((t) => t.id), isNot(contains('fruit_garden')));
    expect(catalog.replacementFor('fruit_garden'), 'countries');
  });

  test('who moves where', () {
    expect(catalog.replacementFor('seasons'), 'countries');
    expect(catalog.replacementFor('no_such_theme'), 'countries');
    expect(catalog.replacementFor('town'), isNull);
    expect(catalog.replacementFor(null), isNull, reason: 'onboarding handles that');
  });

  testWidgets('a Seasons user is moved, told, and keeps coins and minutes',
      (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'ui.locale': 'tr', 'game.themeId': 'seasons', 'focus.fullscreen': false});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final t0 = DateTime(2026, 12, 1, 9);
    await tester.runAsync(() async {
      await db.into(db.focusSessions).insert(FocusSessionsCompanion.insert(
            id: 's1',
            phase: 'focus',
            startedAt: t0,
            endedAt: t0.add(const Duration(minutes: 25)),
            plannedSeconds: 1500,
            creditedMinutes: 25,
            status: 'completed',
            themeId: const Value('seasons'),
            levelId: const Value('seasons.spring'),
          ));
      await db.into(db.coinLedger).insert(
          CoinLedgerCompanion.insert(delta: 25, reason: 'focus', createdAt: t0));
      await db.into(db.plants).insert(PlantsCompanion.insert(
          themeId: 'seasons', levelId: 'seasons.spring', sessionId: 's1', createdAt: t0));
    });

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
        catalogSourceProvider.overrideWithValue(_Cat()),
        sessionNotifierProvider.overrideWithValue(_NoNotif()),
      ],
      child: const StudyMateApp(),
    ));
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(prefs.getString('game.themeId'), 'countries');
    expect(find.textContaining('"Mevsimler" dünyası kaldırıldı'), findsOneWidget);
    expect(find.textContaining('Dünya Turu'), findsWidgets);

    // Nothing was deleted: minutes and coins still count.
    final (sessions, coins, plants) = (await tester.runAsync(() async => (
          await db.completedFocusSessions(),
          await db.coinBalance(),
          await db.plantsFor('seasons'),
        )))!;
    expect(sessions, hasLength(1));
    expect(coins, 25);
    expect(plants, hasLength(1));
    final stats = StudyStats.compute(
      [for (final r in sessions) CompletedFocus(endedAt: r.endedAt, minutes: r.creditedMinutes)],
      t0.add(const Duration(days: 1)),
    );
    expect(stats.totalMinutes, 25);

    await tester.pumpWidget(const SizedBox());
  });
}
