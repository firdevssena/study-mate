/// Theme / level catalog. Data lives outside the code (assets JSON now,
/// Firestore + cache in phase 3) so new themes ship without an app update.
library;

/// A text with one value per language code, e.g. {"tr": "Elma", "en": "Apple"}.
class LocalizedText {
  const LocalizedText(this.values);
  factory LocalizedText.fromJson(Object? json) =>
      LocalizedText(Map<String, String>.from(json! as Map));

  final Map<String, String> values;

  String of(String languageCode) =>
      values[languageCode] ?? values['en'] ?? values.values.first;
}

class Level {
  const Level({
    required this.id,
    required this.order,
    required this.name,
    required this.emoji,
    required this.requiredMinutes,
    required this.coinPrice,
    required this.adUnlockable,
  });

  factory Level.fromJson(Map<String, Object?> j) => Level(
        id: j['id']! as String,
        order: j['order']! as int,
        name: LocalizedText.fromJson(j['name']),
        emoji: j['emoji']! as String,
        requiredMinutes: j['requiredMinutes']! as int,
        coinPrice: j['coinPrice']! as int,
        adUnlockable: (j['adUnlockable'] as bool?) ?? false,
      );

  final String id;
  final int order;
  final LocalizedText name;

  /// Placeholder visual until real art is added (see docs/ASSETS.md).
  final String emoji;

  /// Minutes studied *in this theme* that unlock the level for free.
  final int requiredMinutes;
  final int coinPrice;
  final bool adUnlockable;
}

class StudyTheme {
  const StudyTheme({
    required this.id,
    required this.order,
    required this.name,
    required this.description,
    required this.emoji,
    required this.levels,
  });

  factory StudyTheme.fromJson(Map<String, Object?> j) => StudyTheme(
        id: j['id']! as String,
        order: j['order']! as int,
        name: LocalizedText.fromJson(j['name']),
        description: LocalizedText.fromJson(j['description']),
        emoji: j['emoji']! as String,
        levels: [
          for (final l in j['levels']! as List)
            Level.fromJson(Map<String, Object?>.from(l as Map)),
        ]..sort((a, b) => a.order.compareTo(b.order)),
      );

  final String id;
  final int order;
  final LocalizedText name;
  final LocalizedText description;
  final String emoji;
  final List<Level> levels;

  Level? levelById(String id) {
    for (final l in levels) {
      if (l.id == id) return l;
    }
    return null;
  }
}

class Catalog {
  const Catalog({required this.version, required this.themes});

  factory Catalog.fromJson(Map<String, Object?> j) => Catalog(
        version: j['version']! as int,
        themes: [
          for (final t in j['themes']! as List)
            StudyTheme.fromJson(Map<String, Object?>.from(t as Map)),
        ]..sort((a, b) => a.order.compareTo(b.order)),
      );

  final int version;
  final List<StudyTheme> themes;

  StudyTheme? themeById(String id) {
    for (final t in themes) {
      if (t.id == id) return t;
    }
    return null;
  }
}
