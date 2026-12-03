import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../data/app_database.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog.dart';
import '../../settings/application/settings_controller.dart';
import '../domain/progress_rules.dart';

class ProgressSnapshot {
  const ProgressSnapshot({
    required this.theme,
    required this.themeMinutes,
    required this.coins,
    required this.unlockedIds,
    required this.plants,
    required this.selectedLevel,
  });

  final StudyTheme theme;
  final int themeMinutes;
  final int coins;
  final Set<String> unlockedIds;
  final List<Plant> plants;
  final Level selectedLevel;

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
  });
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

  Future<ProgressSnapshot?> snapshot() async {
    final themeId = _ref.read(settingsProvider).selectedThemeId;
    if (themeId == null) return null;
    final catalog = await _ref.read(catalogProvider.future);
    final theme = catalog.themeById(themeId) ?? catalog.themes.first;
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
    );
  }

  Future<void> selectLevel(String themeId, String levelId) async {
    await _ref
        .read(sharedPreferencesProvider)
        .setString(_levelKey(themeId), levelId);
    _ref.invalidate(progressProvider);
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
    _ref.invalidate(progressProvider);
    return Reward(
      minutes: minutes,
      coins: coins,
      newLevels: newLevels,
      revivedCount: revived,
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
    _ref.invalidate(progressProvider);
    return wilted;
  }

  /// Spends coins to open a level. Returns false if not affordable.
  Future<bool> buyLevel(Level level) async {
    final snap = await snapshot();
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
    _ref.invalidate(progressProvider);
    return true;
  }
}

final progressServiceProvider = Provider(ProgressService.new);

final progressProvider = FutureProvider<ProgressSnapshot?>((ref) {
  ref.watch(settingsProvider.select((s) => s.selectedThemeId));
  return ref.read(progressServiceProvider).snapshot();
});
