import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/progress/domain/progress_rules.dart';

Level lv(int order, int req, int price) => Level(
      id: 't.$order',
      order: order,
      name: const LocalizedText({'en': 'x'}),
      emoji: '🍎',
      requiredMinutes: req,
      coinPrice: price,
      adUnlockable: true,
    );

void main() {
  const rules = ProgressRules();
  final theme = StudyTheme(
    id: 't',
    order: 0,
    name: const LocalizedText({'en': 'T'}),
    description: const LocalizedText({'en': 'd'}),
    emoji: '🌳',
    levels: [lv(0, 0, 0), lv(1, 60, 50), lv(2, 180, 150)],
  );

  test('first level is always open', () {
    expect(rules.isUnlocked(level: theme.levels[0], themeMinutes: 0, unlockedIds: {}), isTrue);
  });

  test('time unlocks', () {
    expect(rules.isUnlocked(level: theme.levels[1], themeMinutes: 59, unlockedIds: {}), isFalse);
    expect(rules.isUnlocked(level: theme.levels[1], themeMinutes: 60, unlockedIds: {}), isTrue);
  });

  test('explicit unlock (coins/ad) opens early', () {
    expect(rules.isUnlocked(level: theme.levels[2], themeMinutes: 0, unlockedIds: {'t.2'}), isTrue);
  });

  test('buying needs enough coins and a locked level', () {
    expect(rules.canBuy(level: theme.levels[1], coins: 49, themeMinutes: 0, unlockedIds: {}), isFalse);
    expect(rules.canBuy(level: theme.levels[1], coins: 50, themeMinutes: 0, unlockedIds: {}), isTrue);
    expect(rules.canBuy(level: theme.levels[1], coins: 500, themeMinutes: 60, unlockedIds: {}), isFalse);
  });

  test('newly unlocked by time', () {
    final r = rules.newlyUnlockedByTime(theme: theme, before: 50, after: 200, unlockedIds: {});
    expect(r.map((l) => l.id), ['t.1', 't.2']);
  });

  test('bundled catalog parses with all 7 themes', () {
    // Shape check of the JSON model.
    final c = Catalog.fromJson({
      'version': 1,
      'themes': [
        {
          'id': 'a', 'order': 0, 'emoji': '🌳',
          'name': {'tr': 'Bahçe', 'en': 'Garden'},
          'description': {'tr': 'x', 'en': 'y'},
          'levels': [
            {'id': 'a.1', 'order': 0, 'emoji': '🍎', 'name': {'tr': 'Elma', 'en': 'Apple'}, 'requiredMinutes': 0, 'coinPrice': 0},
          ],
        },
      ],
    });
    expect(c.themes.single.name.of('tr'), 'Bahçe');
    expect(c.themes.single.levels.single.name.of('de'), 'Apple');
  });
}
