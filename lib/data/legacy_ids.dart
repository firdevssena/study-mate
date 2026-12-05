/// Ids that changed between catalog versions, and the moves that carry
/// users' progress over. Mapping is by level order, so whatever position a
/// user had reached stays open in the new theme.
library;

import 'package:shared_preferences/shared_preferences.dart';

/// Animal Shelter (pets) became the Zoo (wild animals).
const legacyThemeIds = {'animal_shelter': 'zoo'};

const legacyLevelIds = {
  'animal_shelter.cat': 'zoo.rabbit',
  'animal_shelter.dog': 'zoo.penguin',
  'animal_shelter.rabbit': 'zoo.flamingo',
  'animal_shelter.hamster': 'zoo.zebra',
  'animal_shelter.parrot': 'zoo.giraffe',
  'animal_shelter.hedgehog': 'zoo.elephant',
  'animal_shelter.fox': 'zoo.lion',
  'animal_shelter.panda': 'zoo.panda',
};

/// Moves the selected theme and the per-theme selected level stored in
/// preferences. Safe to run on every start.
Future<void> migrateLegacyPrefs(SharedPreferences p) async {
  final theme = p.getString('game.themeId');
  if (legacyThemeIds[theme] case final next?) {
    await p.setString('game.themeId', next);
  }
  for (final MapEntry(key: oldTheme, value: newTheme) in legacyThemeIds.entries) {
    final oldKey = 'game.level.$oldTheme';
    final level = p.getString(oldKey);
    if (level == null) continue;
    await p.setString('game.level.$newTheme', legacyLevelIds[level] ?? level);
    await p.remove(oldKey);
  }
}
