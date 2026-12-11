import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../data/app_database.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog.dart';
import '../../settings/application/settings_controller.dart';
import '../../world/domain/layout.dart';
import '../../world/domain/world_scene.dart';
import '../domain/progress_rules.dart';

class ProgressSnapshot {
  const ProgressSnapshot({
    required this.theme,
    required this.themeMinutes,
    required this.coins,
    required this.unlockedIds,
    required this.plants,
    required this.selectedLevel,
    this.unlockedAt = const {},
    this.levelMinutes = const {},
  });

  final StudyTheme theme;
  final int themeMinutes;
  final int coins;
  final Set<String> unlockedIds;
  final List<Plant> plants;
  final Level selectedLevel;

  /// When explicitly unlocked levels were opened (time / coins / …).
  final Map<String, DateTime> unlockedAt;

  /// Completed focus minutes spent building each level.
  final Map<String, int> levelMinutes;

  /// The level's opening date: its unlock, or else its first build.
  DateTime? openedAt(Level l) {
    final unlock = unlockedAt[l.id];
    if (unlock != null) return unlock;
    for (final p in plants) {
      if (p.levelId == l.id) return p.createdAt;
    }
    return null;
  }

  List<PlacedItem> get placedItems =>
      [for (final p in plants) (levelId: p.levelId, wilted: p.wilted)];

  bool isUnlocked(Level l, [ProgressRules rules = const ProgressRules()]) =>
      rules.isUnlocked(
        level: l,
        themeMinutes: themeMinutes,
        unlockedIds: unlockedIds,
      );

  Level? get nextLockedLevel {
    for (final l in theme.levels) {
      if (!isUnlocked(l)) return l;
    }
    return null;
  }
}

class Reward {
  const Reward({
    required this.minutes,
    required this.coins,
    required this.newLevels,
    required this.revivedCount,
    this.builtLevelId,
  });

  /// The level that got built (for the world's "pop" animation).
  final String? builtLevelId;
  final int minutes;
  final int coins;
  final List<Level> newLevels;
  final int revivedCount;
}

class ProgressService {
  ProgressService(this._ref);
  final Ref _ref;
  static const rules = ProgressRules();

  AppDatabase get _db => _ref.read(databaseProvider);

  String _levelKey(String themeId) => 'game.level.$themeId';

  /// Progress in [themeId], or in the selected theme when omitted.
  Future<ProgressSnapshot?> snapshot({String? themeId}) async {
    themeId ??= _ref.read(settingsProvider).selectedThemeId;
    if (themeId == null) return null;
    final catalog = await _ref.read(catalogProvider.future);
    final base = catalog.themeById(themeId) ?? catalog.themes.first;
    await _firstLayout(base);
    final theme = LayoutRules.apply(base, layoutOf(base.id));
    final minutes = await _db.themeMinutes(theme.id);
    final unlocked = await _db.unlockedIds();
    final storedLevel = _ref
        .read(sharedPreferencesProvider)
        .getString(_levelKey(theme.id));
    bool open(Level l) => rules.isUnlocked(
        level: l, themeMinutes: minutes, unlockedIds: unlocked);
    final stored = theme.levelById(storedLevel ?? '');
    final selected = stored != null && open(stored)
        ? stored
        : theme.levels.lastWhere(open, orElse: () => theme.levels.first);
    return ProgressSnapshot(
      theme: theme,
      themeMinutes: minutes,
      coins: await _db.coinBalance(),
      unlockedIds: unlocked,
      plants: await _db.plantsFor(theme.id),
      selectedLevel: selected,
      unlockedAt: await _db.unlockDates(theme.id),
      levelMinutes: await _db.levelMinutes(theme.id),
    );
  }

  void _changed() {
    _ref.invalidate(progressProvider);
    _ref.invalidate(worldSnapshotProvider);
  }

  String _layoutKey(String themeId) => 'world.layout.$themeId';

  /// How the player arranged [themeId] (empty: as designed).
  WorldLayout layoutOf(String themeId) =>
      LayoutRules.decode(_ref.read(sharedPreferencesProvider).getString(_layoutKey(themeId)));

  /// A brand-new town gets a layout of its own, once. Towns already being
  /// built keep theirs.
  Future<void> _firstLayout(StudyTheme t) async {
    final prefs = _ref.read(sharedPreferencesProvider);
    if (!LayoutRules.startsShuffled(t) || prefs.containsKey(_layoutKey(t.id))) return;
    final fresh = (await _db.plantsFor(t.id)).isEmpty;
    final layout = fresh ? LayoutRules.shuffled(t, math.Random()) : const <String, String>{};
    await prefs.setString(_layoutKey(t.id), LayoutRules.encode(layout));
  }

  /// Swaps two items' spots in [themeId].
  Future<void> swapSpots(String themeId, String a, String b) async {
    final next = LayoutRules.swap(layoutOf(themeId), a, b);
    await _ref.read(sharedPreferencesProvider).setString(_layoutKey(themeId), LayoutRules.encode(next));
    _changed();
  }

  /// Puts every item of [themeId] back where it was designed to be.
  Future<void> resetLayout(String themeId) async {
    await _ref.read(sharedPreferencesProvider).remove(_layoutKey(themeId));
    _changed();
  }

  Future<void> selectLevel(String themeId, String levelId) async {
    await _ref
        .read(sharedPreferencesProvider)
        .setString(_levelKey(themeId), levelId);
    _changed();
  }

  /// Saves a finished focus session and grants its rewards atomically.
  Future<Reward> recordCompletedFocus({
    required String sessionId,
    required DateTime startedAt,
    required DateTime endedAt,
    required int plannedSeconds,
  }) async {
    final snap = await snapshot();
    final minutes = plannedSeconds ~/ 60;
    final coins = rules.coinsFor(minutes);
    var revived = 0;
    final newLevels = snap == null
        ? <Level>[]
        : rules.newlyUnlockedByTime(
            theme: snap.theme,
            before: snap.themeMinutes,
            after: snap.themeMinutes + minutes,
            unlockedIds: snap.unlockedIds,
          );

    await _db.transaction(() async {
      // Already recorded (the app was closed mid-save): don't pay twice.
      final seen = await (_db.select(_db.focusSessions)
            ..where((f) => f.id.equals(sessionId)))
          .getSingleOrNull();
      if (seen != null) return;
      await _db.into(_db.focusSessions).insert(FocusSessionsCompanion.insert(
            id: sessionId,
            phase: 'focus',
            startedAt: startedAt,
            endedAt: endedAt,
            plannedSeconds: plannedSeconds,
            creditedMinutes: minutes,
            status: 'completed',
            themeId: Value(snap?.theme.id),
            levelId: Value(snap?.selectedLevel.id),
          ));
      await _db.into(_db.coinLedger).insert(CoinLedgerCompanion.insert(
            delta: coins,
            reason: 'focus',
            refId: Value(sessionId),
            createdAt: endedAt,
          ));
      if (snap != null) {
        // A completed session brings wilted plants back to life.
        revived = await (_db.update(_db.plants)
              ..where((p) => p.themeId.equals(snap.theme.id) & p.wilted))
            .write(const PlantsCompanion(wilted: Value(false)));
        await _db.into(_db.plants).insert(PlantsCompanion.insert(
              themeId: snap.theme.id,
              levelId: snap.selectedLevel.id,
              sessionId: sessionId,
              createdAt: endedAt,
            ));
        for (final l in newLevels) {
          await _db.into(_db.unlocks).insertOnConflictUpdate(
              UnlocksCompanion.insert(
                  itemId: l.id,
                  themeId: snap.theme.id,
                  via: UnlockVia.time.name,
                  unlockedAt: endedAt));
        }
      }
    });
    _changed();
    return Reward(
      minutes: minutes,
      coins: coins,
      newLevels: newLevels,
      revivedCount: revived,
      builtLevelId: snap?.selectedLevel.id,
    );
  }

  /// Records a given-up session. Returns true if a plant wilted.
  Future<bool> recordAbandoned({
    required String sessionId,
    required String phase,
    required DateTime startedAt,
    required DateTime endedAt,
    required int plannedSeconds,
    required bool penalize,
  }) async {
    final snap = await snapshot();
    var wilted = false;
    await _db.transaction(() async {
      await _db.into(_db.focusSessions).insert(FocusSessionsCompanion.insert(
            id: sessionId,
            phase: phase,
            startedAt: startedAt,
            endedAt: endedAt,
            plannedSeconds: plannedSeconds,
            creditedMinutes: 0,
            status: 'abandoned',
            themeId: Value(snap?.theme.id),
            levelId: Value(snap?.selectedLevel.id),
          ));
      if (penalize && snap != null) {
        // Gentle penalty: only the newest healthy plant wilts, and the next
        // completed session revives it.
        final healthy = snap.plants.where((p) => !p.wilted).toList();
        if (healthy.isNotEmpty) {
          await (_db.update(_db.plants)
                ..where((p) => p.id.equals(healthy.last.id)))
              .write(const PlantsCompanion(wilted: Value(true)));
          wilted = true;
        }
      }
    });
    _changed();
    return wilted;
  }

  /// Spends coins to open a level. Returns false if not affordable.
  Future<bool> buyLevel(Level level) async {
    final catalog = await _ref.read(catalogProvider.future);
    final snap =
        await snapshot(themeId: catalog.themeOfLevel(level.id)?.id);
    if (snap == null) return false;
    if (!rules.canBuy(
        level: level,
        coins: snap.coins,
        themeMinutes: snap.themeMinutes,
        unlockedIds: snap.unlockedIds)) {
      return false;
    }
    final now = _ref.read(clockProvider)();
    await _db.transaction(() async {
      await _db.into(_db.coinLedger).insert(CoinLedgerCompanion.insert(
            delta: -level.coinPrice,
            reason: 'unlock',
            refId: Value(level.id),
            createdAt: now,
          ));
      await _db.into(_db.unlocks).insert(UnlocksCompanion.insert(
            itemId: level.id,
            themeId: snap.theme.id,
            via: UnlockVia.coins.name,
            unlockedAt: now,
          ));
    });
    _changed();
    return true;
  }

  /// Pays a leaderboard prize once per [refId] (e.g. the week). False when
  /// it was already paid.
  Future<bool> awardPrize(int coins, String refId) async {
    if (coins <= 0) return false;
    final paid = await (_db.select(_db.coinLedger)
          ..where((c) => c.reason.equals('rank') & c.refId.equals(refId)))
        .get();
    if (paid.isNotEmpty) return false;
    await _db.into(_db.coinLedger).insert(CoinLedgerCompanion.insert(
          delta: coins,
          reason: 'rank',
          refId: Value(refId),
          createdAt: _ref.read(clockProvider)(),
        ));
    _changed();
    return true;
  }
}

final progressServiceProvider = Provider(ProgressService.new);

final progressProvider = FutureProvider<ProgressSnapshot?>((ref) {
  ref.watch(settingsProvider.select((s) => s.selectedThemeId));
  return ref.read(progressServiceProvider).snapshot();
});

/// Progress of any theme, for browsing other worlds without switching.
final worldSnapshotProvider =
    FutureProvider.family<ProgressSnapshot?, String>((ref, themeId) {
  ref.watch(settingsProvider.select((s) => s.selectedThemeId));
  return ref.read(progressServiceProvider).snapshot(themeId: themeId);
});
