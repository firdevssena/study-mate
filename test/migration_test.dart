import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_mate/data/app_database.dart';
import 'package:study_mate/data/legacy_ids.dart';

void main() {
  test('v1 → v2: Animal Shelter progress moves to the Zoo, by order', () async {
    final dir = await Directory.systemTemp.createTemp('study_mate_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    final t = DateTime(2026, 11, 20, 10);

    // A version-1 database with shelter progress: cat, dog and rabbit built,
    // rabbit (3rd level) bought with coins.
    final v1 = AppDatabase(NativeDatabase(file));
    await v1.into(v1.focusSessions).insert(FocusSessionsCompanion.insert(
          id: 's1',
          phase: 'focus',
          startedAt: t,
          endedAt: t.add(const Duration(minutes: 25)),
          plannedSeconds: 1500,
          creditedMinutes: 25,
          status: 'completed',
          themeId: const Value('animal_shelter'),
          levelId: const Value('animal_shelter.cat'),
        ));
    for (final l in ['cat', 'dog', 'rabbit']) {
      await v1.into(v1.plants).insert(PlantsCompanion.insert(
          themeId: 'animal_shelter', levelId: 'animal_shelter.$l', sessionId: 's1', createdAt: t));
    }
    await v1.into(v1.unlocks).insert(UnlocksCompanion.insert(
        itemId: 'animal_shelter.rabbit', themeId: 'animal_shelter', via: 'coins', unlockedAt: t));
    // Unrelated progress must not change.
    await v1.into(v1.plants).insert(PlantsCompanion.insert(
        themeId: 'town', levelId: 'town.house', sessionId: 's0', createdAt: t));
    await v1.customStatement('PRAGMA user_version = 1');
    await v1.close();

    // Reopen with the current schema: the upgrade runs.
    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final zoo = await db.plantsFor('zoo');
    expect(zoo.map((p) => p.levelId), ['zoo.rabbit', 'zoo.penguin', 'zoo.flamingo']);
    expect(await db.plantsFor('animal_shelter'), isEmpty);
    expect(await db.plantsFor('town'), hasLength(1));
    expect(await db.unlockedIds(), {'zoo.flamingo'}, reason: 'the 3rd level stays open');
    expect(await db.themeMinutes('zoo'), 25);
    expect(await db.levelMinutes('zoo'), {'zoo.rabbit': 25});
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, 2);
  });

  test('the id map keeps every level and its order', () {
    expect(legacyLevelIds, hasLength(8));
    expect(legacyLevelIds.values.toSet(), hasLength(8));
    expect(legacyLevelIds.values.every((id) => id.startsWith('zoo.')), isTrue);
  });

  test('preferences: selected theme and level move too; others untouched', () async {
    SharedPreferences.setMockInitialValues({
      'game.themeId': 'animal_shelter',
      'game.level.animal_shelter': 'animal_shelter.dog',
      'game.level.town': 'town.bakery',
    });
    final p = await SharedPreferences.getInstance();
    await migrateLegacyPrefs(p);
    expect(p.getString('game.themeId'), 'zoo');
    expect(p.getString('game.level.zoo'), 'zoo.penguin');
    expect(p.getString('game.level.animal_shelter'), isNull);
    expect(p.getString('game.level.town'), 'town.bakery');
    // Running again is harmless.
    await migrateLegacyPrefs(p);
    expect(p.getString('game.themeId'), 'zoo');
  });
}
