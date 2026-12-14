/// A dress-up character: skin, hair, clothes and up to two accessories.
/// Pure data, stored as a short code (`cust:…`) so it travels with a room
/// member like the old avatar ids did.
library;

import 'dart:math' as math;
import 'dart:ui' show Color;

// New values go at the end so old codes keep their meaning.
enum HairStyle {
  short,
  long,
  bun,
  curly,
  bob,
  ponytail,
  none,
  spiky,
  braids,
  afro,
  mohawk,
  wavy,
}

enum HeadItem {
  none,
  cap,
  beanie,
  headphones,
  bow,
  beret,
  bandana,
  flower,
  crown,
}

enum FaceItem {
  none,
  glasses,
  sunglasses,
  beard,
  round,
  mustache,
  earrings,
  freckles,
}

enum Outfit { none, hoodie, collar, jacket, tie, scarf }

/// The face: eyes, mouth and brows together.
enum Mood { smile, grin, wink, surprised, sleepy, calm }

abstract final class Swatches {
  static const skin = [
    Color(0xFFFBE3D0),
    Color(0xFFF3CFB0),
    Color(0xFFE1B08A),
    Color(0xFFC88E66),
    Color(0xFF9C6545),
    Color(0xFF6E4430),
  ];
  static const hair = [
    Color(0xFF2A2420),
    Color(0xFF5A3826),
    Color(0xFF8E5A34),
    Color(0xFFC0602E),
    Color(0xFFE8C77E),
    Color(0xFFD9D4CC),
    Color(0xFFD66A9A),
    Color(0xFF5E8BD6),
  ];
  static const clothes = [
    Color(0xFF6FB487),
    Color(0xFF4A7559),
    Color(0xFF5C8FD0),
    Color(0xFF2F4A78),
    Color(0xFFE8C45A),
    Color(0xFFEB9558),
    Color(0xFFE06A60),
    Color(0xFFCB7BB0),
    Color(0xFF9479C9),
    Color(0xFFF2EDE4),
    Color(0xFF8A8F98),
    Color(0xFF3A3A40),
  ];
  static const accessory = [
    Color(0xFFE06A60),
    Color(0xFFF08DB0),
    Color(0xFFE8C45A),
    Color(0xFF6FB487),
    Color(0xFF5C8FD0),
    Color(0xFF9479C9),
    Color(0xFFF2EDE4),
    Color(0xFF3A3A40),
  ];
}

class Character {
  const Character({
    this.skinColor = const Color(0xFFF3CFB0),
    this.hair = HairStyle.short,
    this.hairTint = const Color(0xFF5A3826),
    this.topColor = const Color(0xFF6FB487),
    this.legsColor = const Color(0xFF2F4A78),
    this.head = HeadItem.none,
    this.face = FaceItem.none,
    this.outfit = Outfit.none,
    this.accentColor = const Color(0xFFE06A60),
    this.mood = Mood.smile,
  });

  /// From the old palette indices (codes saved before colours were free).
  factory Character.indexed({
    int skin = 1,
    HairStyle hair = HairStyle.short,
    int hairColor = 1,
    int top = 0,
    int legs = 3,
    HeadItem head = HeadItem.none,
    FaceItem face = FaceItem.none,
    int accent = 0,
  }) => Character(
    skinColor: Swatches.skin[skin % Swatches.skin.length],
    hair: hair,
    hairTint: Swatches.hair[hairColor % Swatches.hair.length],
    topColor: Swatches.clothes[top % Swatches.clothes.length],
    legsColor: Swatches.clothes[legs % Swatches.clothes.length],
    head: head,
    face: face,
    accentColor: Swatches.accessory[accent % Swatches.accessory.length],
  );

  final Color skinColor, hairTint, topColor, legsColor, accentColor;
  final HairStyle hair;
  final HeadItem head;
  final FaceItem face;
  final Outfit outfit;
  final Mood mood;

  static const prefix = 'cust:';
  static const prefix2 = 'cust2:';

  Character copyWith({
    Color? skinColor,
    HairStyle? hair,
    Color? hairTint,
    Color? topColor,
    Color? legsColor,
    HeadItem? head,
    FaceItem? face,
    Outfit? outfit,
    Color? accentColor,
    Mood? mood,
  }) => Character(
    skinColor: skinColor ?? this.skinColor,
    hair: hair ?? this.hair,
    hairTint: hairTint ?? this.hairTint,
    topColor: topColor ?? this.topColor,
    legsColor: legsColor ?? this.legsColor,
    head: head ?? this.head,
    face: face ?? this.face,
    outfit: outfit ?? this.outfit,
    accentColor: accentColor ?? this.accentColor,
    mood: mood ?? this.mood,
  );

  static String _hex(Color c) =>
      (c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0');

  /// `cust2:` + five RGB colours (6 hex digits each) + four style digits,
  /// and a fifth for the mood unless it is the usual smile (older codes).
  String encode() =>
      prefix2 +
      [skinColor, hairTint, topColor, legsColor, accentColor].map(_hex).join() +
      [
        hair.index,
        head.index,
        face.index,
        outfit.index,
        if (mood != Mood.smile) mood.index,
      ].map((n) => n.toRadixString(36)).join();

  static Character? decode(String s) {
    if (s.startsWith(prefix2)) {
      final body = s.substring(prefix2.length);
      if (body.length != 34 && body.length != 35) return null;
      final cs = <Color>[];
      for (var i = 0; i < 5; i++) {
        final v = int.tryParse(body.substring(i * 6, i * 6 + 6), radix: 16);
        if (v == null) return null;
        cs.add(Color(0xFF000000 | v));
      }
      final d = [
        for (final c in body.substring(30).split(''))
          int.tryParse(c, radix: 36) ?? -1,
      ];
      if (d.any((n) => n < 0) ||
          d[0] >= HairStyle.values.length ||
          d[1] >= HeadItem.values.length ||
          d[2] >= FaceItem.values.length ||
          d[3] >= Outfit.values.length ||
          (d.length > 4 && d[4] >= Mood.values.length)) {
        return null;
      }
      return Character(
        skinColor: cs[0],
        hairTint: cs[1],
        topColor: cs[2],
        legsColor: cs[3],
        accentColor: cs[4],
        hair: HairStyle.values[d[0]],
        head: HeadItem.values[d[1]],
        face: FaceItem.values[d[2]],
        outfit: Outfit.values[d[3]],
        mood: d.length > 4 ? Mood.values[d[4]] : Mood.smile,
      );
    }
    if (!s.startsWith(prefix) || s.length != prefix.length + 8) return null;
    final d = [
      for (final c in s.substring(prefix.length).split(''))
        int.tryParse(c, radix: 36) ?? -1,
    ];
    if (d.any((n) => n < 0) ||
        d[1] >= HairStyle.values.length ||
        d[5] >= HeadItem.values.length ||
        d[6] >= FaceItem.values.length) {
      return null;
    }
    return Character.indexed(
      skin: d[0],
      hair: HairStyle.values[d[1]],
      hairColor: d[2],
      top: d[3],
      legs: d[4],
      head: HeadItem.values[d[5]],
      face: FaceItem.values[d[6]],
      accent: d[7],
    );
  }

  /// Any avatar value: a `cust:` code, an old `char:` id, or anything else
  /// (shown as a default character).
  static Character fromAvatar(String avatar) =>
      decode(avatar) ?? presets[avatar] ?? const Character();

  /// The drawn characters from before dress-up, as dress-up characters.
  static final presets = <String, Character>{
    'char:female_adventurer': Character.indexed(
      skin: 1,
      hair: HairStyle.long,
      hairColor: 3,
      top: 0,
      legs: 1,
    ),
    'char:female_person': Character.indexed(
      skin: 4,
      hair: HairStyle.bun,
      hairColor: 0,
      top: 7,
      legs: 3,
    ),
    'char:male_adventurer': Character.indexed(
      skin: 2,
      hair: HairStyle.short,
      hairColor: 1,
      top: 5,
      legs: 10,
      head: HeadItem.cap,
      accent: 4,
    ),
    'char:male_person': Character.indexed(
      skin: 5,
      hair: HairStyle.curly,
      hairColor: 0,
      top: 2,
      legs: 11,
      face: FaceItem.beard,
    ),
    'char:robot': Character.indexed(
      skin: 0,
      hair: HairStyle.ponytail,
      hairColor: 7,
      top: 8,
      legs: 11,
      head: HeadItem.headphones,
      accent: 7,
    ),
  };

  static Character random([math.Random? r]) {
    final rnd = r ?? math.Random();
    T pick<T>(List<T> xs) => xs[rnd.nextInt(xs.length)];
    return Character(
      skinColor: pick(Swatches.skin),
      hair: pick(HairStyle.values),
      hairTint: pick(Swatches.hair),
      topColor: pick(Swatches.clothes),
      legsColor: pick(Swatches.clothes),
      head: rnd.nextDouble() < 0.5 ? HeadItem.none : pick(HeadItem.values),
      face: rnd.nextDouble() < 0.6 ? FaceItem.none : pick(FaceItem.values),
      outfit: rnd.nextDouble() < 0.5 ? Outfit.none : pick(Outfit.values),
      accentColor: pick(Swatches.accessory),
      mood: pick(Mood.values),
    );
  }

  /// Layers back to front, each with its tint (null keeps its colours).
  List<(String, Color?)> layers() => [
    ('legs', legsColor),
    ('top', topColor),
    if (outfit != Outfit.none)
      (
        'outfit_${outfit.name}',
        switch (outfit) {
          Outfit.hoodie || Outfit.collar => topColor,
          _ => accentColor,
        },
      ),
    ('skin', skinColor),
    ('base', null),
    ('expr_${mood.name}', null),
    ('brows_${mood.name}', hairTint),
    if (hair != HairStyle.none) ('hair_${hair.name}', hairTint),
    if (face != FaceItem.none)
      (
        'face_${face.name}',
        switch (face) {
          FaceItem.sunglasses || FaceItem.freckles => null,
          FaceItem.beard || FaceItem.mustache => hairTint,
          _ => accentColor,
        },
      ),
    if (head != HeadItem.none) ('head_${head.name}', accentColor),
  ];

  @override
  bool operator ==(Object other) =>
      other is Character && other.encode() == encode();

  @override
  int get hashCode => encode().hashCode;
}
