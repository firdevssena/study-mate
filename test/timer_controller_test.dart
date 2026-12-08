import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_mate/core/providers.dart';
import 'package:study_mate/data/app_database.dart';
import 'package:study_mate/features/catalog/data/catalog_repository.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/progress/application/progress_service.dart';
import 'package:study_mate/features/settings/application/settings_controller.dart';
import 'package:study_mate/features/timer/application/timer_controller.dart';
import 'package:study_mate/features/timer/data/notification_service.dart';
import 'package:study_mate/features/timer/domain/pomodoro.dart';

class FakeNotifier implements SessionNotifier {
  final scheduled = <DateTime>[];
  var cancels = 0;
  @override
  Future<void> init() async {}
  @override
  Future<void> requestPermission() async {}
  @override
  Future<void> scheduleSessionEnd(
          {required DateTime at, required String title, required String body}) async =>
      scheduled.add(at);
  @override
  Future<void> cancelSessionEnd() async => cancels++;
}

class FileCatalog implements CatalogSource {
  @override
  Future<Catalog> load() async => Catalog.fromJson(jsonDecode(
          File('assets/catalog/catalog.json').readAsStringSync())
      as Map<String, Object?>);
}

void main() {
  late DateTime now;
  late ProviderContainer c;
  late FakeNotifier notifier;

  Future<ProviderContainer> make() async {
    SharedPreferences.setMockInitialValues({'game.themeId': 'fruit_garden'});
    final prefs = await SharedPreferences.getInstance();
    notifier = FakeNotifier();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      databaseProvider.overrideWith((ref) {
        final db = AppDatabase(NativeDatabase.memory());
        ref.onDispose(db.close);
        return db;
      }),
      clockProvider.overrideWithValue(() => now),
      catalogSourceProvider.overrideWithValue(FileCatalog()),
      sessionNotifierProvider.overrideWithValue(notifier),
    ]);
    container.read(timerControllerProvider.notifier).notificationText =
        (_) => (title: 't', body: 'b');
    return container;
  }

  setUp(() async {
    now = DateTime(2026, 12, 3, 9);
    c = await make();
  });
  tearDown(() => c.dispose());

  TimerController ctrl() => c.read(timerControllerProvider.notifier);
  TimerState state() => c.read(timerControllerProvider);

  test('full focus session grants minutes, coins and a plant', () async {
    await ctrl().start();
    expect(state().active, isNotNull);
    expect(notifier.scheduled.single, now.add(const Duration(minutes: 25)));

    now = now.add(const Duration(minutes: 30)); // app was in background
    await ctrl().refresh();

    expect(state().active, isNull);
    final event = state().event as FocusCompleted;
    expect(event.reward.minutes, 25);
    expect(event.reward.coins, 25);
    expect(event.reward.builtLevelId, 'fruit_garden.apple');
    expect(state().nextPhase, Phase.shortBreak);

    final snap = (await c.read(progressServiceProvider).snapshot())!;
    expect(snap.coins, 25);
    expect(snap.themeMinutes, 25);
    expect(snap.plants, hasLength(1));
    expect(snap.levelMinutes, {'fruit_garden.apple': 25});
    expect(snap.openedAt(snap.theme.levels.first), now.subtract(const Duration(minutes: 5)),
        reason: 'first level opens with its first build (session end)');
  });

  test('other worlds can be read without switching', () async {
    final service = c.read(progressServiceProvider);
    final town = (await service.snapshot(themeId: 'town'))!;
    expect(town.theme.id, 'town');
    expect(town.selectedLevel.id, 'town.house');
    expect(c.read(settingsProvider).selectedThemeId, 'fruit_garden');

    // Buying a level of a non-selected world charges and opens that world.
    final db = c.read(databaseProvider);
    await db.into(db.coinLedger).insert(
        CoinLedgerCompanion.insert(delta: 50, reason: 'test', createdAt: now));
    final bakery = town.theme.levelById('town.bakery')!;
    expect(await service.buyLevel(bakery), isTrue);
    final after = (await service.snapshot(themeId: 'town'))!;
    expect(after.isUnlocked(bakery), isTrue);
    expect(after.unlockedAt[bakery.id], now);
    expect(after.coins, 0);
  });

  test('giving up after grace wilts the newest plant; next session revives',
      () async {
    await ctrl().start();
    now = now.add(const Duration(minutes: 25));
    await ctrl().refresh();

    await ctrl().start(Phase.focus);
    now = now.add(const Duration(minutes: 3));
    await ctrl().cancel();
    final ev = state().event as SessionAbandoned;
    expect(ev.wilted, isTrue);
    var snap = (await c.read(progressServiceProvider).snapshot())!;
    expect(snap.plants.single.wilted, isTrue);
    expect(snap.coins, 25, reason: 'no reward for the abandoned session');

    await ctrl().start(Phase.focus);
    now = now.add(const Duration(minutes: 25));
    await ctrl().refresh();
    expect((state().event as FocusCompleted).reward.revivedCount, 1);
    snap = (await c.read(progressServiceProvider).snapshot())!;
    expect(snap.plants.where((p) => p.wilted), isEmpty);
  });

  test('cancel within grace period does not wilt', () async {
    await ctrl().start();
    now = now.add(const Duration(minutes: 25));
    await ctrl().refresh();
    await ctrl().start(Phase.focus);
    now = now.add(const Duration(seconds: 5));
    await ctrl().cancel();
    expect((state().event as SessionAbandoned).wilted, isFalse);
  });

  test('a too-long pause ends the session', () async {
    await ctrl().start();
    now = now.add(const Duration(minutes: 1));
    await ctrl().pause();
    expect(notifier.cancels, greaterThan(0));
    now = now.add(const Duration(minutes: 10));
    await ctrl().refresh();
    final ev = state().event as SessionAbandoned;
    expect(ev.reason, AbandonReason.pauseTooLong);
    expect(state().active, isNull);
  });

  test('running session survives an app restart', () async {
    await ctrl().start();
    final id = state().active!.id;
    final prefs = c.read(sharedPreferencesProvider);
    // New container, same prefs = app killed and reopened.
    final c2 = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      clockProvider.overrideWithValue(() => now),
    ]);
    addTearDown(c2.dispose);
    expect(c2.read(timerControllerProvider).active?.id, id);
  });

  test('buying a level spends coins', () async {
    for (var i = 0; i < 3; i++) {
      await ctrl().start(Phase.focus);
      now = now.add(const Duration(minutes: 25));
      await ctrl().refresh();
    }
    final service = c.read(progressServiceProvider);
    final db = c.read(databaseProvider);
    await db.into(db.coinLedger).insert(CoinLedgerCompanion.insert(
        delta: 200, reason: 'test', createdAt: now));
    var snap = (await service.snapshot())!;
    expect(snap.coins, 275);
    expect(snap.isUnlocked(snap.theme.levels[1]), isTrue,
        reason: '75 min already opened the 60-min level by time');
    final cherry = snap.theme.levelById('fruit_garden.cherry')!; // 180 min or 150 coins
    expect(snap.isUnlocked(cherry), isFalse);
    expect(await service.buyLevel(cherry), isTrue);
    snap = (await service.snapshot())!;
    expect(snap.coins, 125);
    expect(snap.isUnlocked(cherry), isTrue);
    expect(await service.buyLevel(snap.theme.levelById('fruit_garden.pear')!), isFalse,
        reason: '300 coins needed');
  });
}
