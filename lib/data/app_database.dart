import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Every finished or abandoned session. `synced` is for phase 3, when
/// sessions are sent to the server for verification.
class FocusSessions extends Table {
  TextColumn get id => text()();
  TextColumn get phase => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime()();
  IntColumn get plannedSeconds => integer()();
  IntColumn get creditedMinutes => integer()();

  /// completed | abandoned
  TextColumn get status => text()();
  TextColumn get themeId => text().nullable()();
  TextColumn get levelId => text().nullable()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Coins as an append-only ledger: the balance is the sum. Easy to audit
/// and to reconcile with the server later.
class CoinLedger extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get delta => integer()();
  TextColumn get reason => text()();
  TextColumn get refId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

class Unlocks extends Table {
  TextColumn get itemId => text()();
  TextColumn get themeId => text()();
  TextColumn get via => text()();
  DateTimeColumn get unlockedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {itemId};
}

/// The things that "grow": one per completed focus session.
class Plants extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get themeId => text()();
  TextColumn get levelId => text()();
  TextColumn get sessionId => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get wilted => boolean().withDefault(const Constant(false))();
}

@DriftDatabase(tables: [FocusSessions, CoinLedger, Unlocks, Plants])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'study_mate'));

  @override
  int get schemaVersion => 1;

  Future<int> coinBalance() async {
    final sum = coinLedger.delta.sum();
    final row = await (selectOnly(coinLedger)..addColumns([sum])).getSingle();
    return row.read(sum) ?? 0;
  }

  Future<int> themeMinutes(String themeId) async {
    final sum = focusSessions.creditedMinutes.sum();
    final q = selectOnly(focusSessions)
      ..addColumns([sum])
      ..where(focusSessions.themeId.equals(themeId) &
          focusSessions.status.equals('completed'));
    return (await q.getSingle()).read(sum) ?? 0;
  }

  Future<Set<String>> unlockedIds() async =>
      (await select(unlocks).get()).map((u) => u.itemId).toSet();

  /// When each explicitly unlocked level of a theme was opened.
  Future<Map<String, DateTime>> unlockDates(String themeId) async => {
        for (final u in await (select(unlocks)
              ..where((u) => u.themeId.equals(themeId)))
            .get())
          u.itemId: u.unlockedAt,
      };

  /// Completed focus minutes per level of a theme.
  Future<Map<String, int>> levelMinutes(String themeId) async {
    final sum = focusSessions.creditedMinutes.sum();
    final q = selectOnly(focusSessions)
      ..addColumns([focusSessions.levelId, sum])
      ..where(focusSessions.themeId.equals(themeId) &
          focusSessions.status.equals('completed'))
      ..groupBy([focusSessions.levelId]);
    return {
      for (final r in await q.get())
        ?r.read(focusSessions.levelId): r.read(sum) ?? 0,
    };
  }

  Future<List<FocusSession>> completedFocusSessions() => (select(focusSessions)
        ..where((s) => s.status.equals('completed') & s.phase.equals('focus'))
        ..orderBy([(s) => OrderingTerm.asc(s.endedAt)]))
      .get();

  Future<List<Plant>> plantsFor(String themeId) => (select(plants)
        ..where((p) => p.themeId.equals(themeId))
        ..orderBy([(p) => OrderingTerm.asc(p.createdAt)]))
      .get();
}
