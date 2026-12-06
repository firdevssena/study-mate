/// A dress-up character: skin, hair, clothes and up to two accessories.
/// Pure data, stored as a short code (`cust:…`) so it travels with a room
/// member like the old avatar ids did.
library;

import 'dart:math' as math;
import 'dart:ui' show Color;

enum HairStyle { short, long, bun, curly, bob, ponytail, none }

enum HeadItem { none, cap, beanie, headphones, bow }

enum FaceItem { none, glasses, sunglasses, beard }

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
    this.skin = 1,
    this.hair = HairStyle.short,
    this.hairColor = 1,
    this.top = 0,
    this.legs = 3,
    this.head = HeadItem.none,
    this.face = FaceItem.none,
    this.accent = 0,
  });

  /// Indices into [Swatches].
  final int skin, hairColor, top, legs, accent;
  final HairStyle hair;
  final HeadItem head;
  final FaceItem face;

  static const prefix = 'cust:';

  Color get skinColor => Swatches.skin[skin % Swatches.skin.length];
  Color get hairTint => Swatches.hair[hairColor % Swatches.hair.length];
  Color get topColor => Swatches.clothes[top % Swatches.clothes.length];
  Color get legsColor => Swatches.clothes[legs % Swatches.clothes.length];
  Color get accentColor =>
      Swatches.accessory[accent % Swatches.accessory.length];

  Character copyWith({
    int? skin,
    HairStyle? hair,
    int? hairColor,
    int? top,
    int? legs,
    HeadItem? head,
    FaceItem? face,
    int? accent,
  }) => Character(
    skin: skin ?? this.skin,
    hair: hair ?? this.hair,
    hairColor: hairColor ?? this.hairColor,
    top: top ?? this.top,
    legs: legs ?? this.legs,
    head: head ?? this.head,
    face: face ?? this.face,
    accent: accent ?? this.accent,
  );

  /// `cust:` + eight base-36 digits, one per field.
  String encode() =>
      prefix +
      [
        skin,
        hair.index,
        hairColor,
        top,
        legs,
        head.index,
        face.index,
        accent,
      ].map((n) => n.toRadixString(36)).join();

  static Character? decode(String s) {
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
    return Character(
      skin: d[0] % Swatches.skin.length,
      hair: HairStyle.values[d[1]],
      hairColor: d[2] % Swatches.hair.length,
      top: d[3] % Swatches.clothes.length,
      legs: d[4] % Swatches.clothes.length,
      head: HeadItem.values[d[5]],
      face: FaceItem.values[d[6]],
      accent: d[7] % Swatches.accessory.length,
    );
  }

  /// Any avatar value: a `cust:` code, an old `char:` id, or anything else
  /// (shown as a default character).
  static Character fromAvatar(String avatar) =>
      decode(avatar) ?? presets[avatar] ?? const Character();

  /// The drawn characters from before dress-up, as dress-up characters.
  static const presets = <String, Character>{
    'char:female_adventurer': Character(
      skin: 1,
      hair: HairStyle.long,
      hairColor: 3,
      top: 0,
      legs: 1,
    ),
    'char:female_person': Character(
      skin: 4,
      hair: HairStyle.bun,
      hairColor: 0,
      top: 7,
      legs: 3,
    ),
    'char:male_adventurer': Character(
      skin: 2,
      hair: HairStyle.short,
      hairColor: 1,
      top: 5,
      legs: 10,
      head: HeadItem.cap,
      accent: 4,
    ),
    'char:male_person': Character(
      skin: 5,
      hair: HairStyle.curly,
      hairColor: 0,
      top: 2,
      legs: 11,
      face: FaceItem.beard,
    ),
    'char:robot': Character(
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
      skin: rnd.nextInt(Swatches.skin.length),
      hair: pick(HairStyle.values),
      hairColor: rnd.nextInt(Swatches.hair.length),
      top: rnd.nextInt(Swatches.clothes.length),
      legs: rnd.nextInt(Swatches.clothes.length),
      head: rnd.nextDouble() < 0.5 ? HeadItem.none : pick(HeadItem.values),
      face: rnd.nextDouble() < 0.6 ? FaceItem.none : pick(FaceItem.values),
      accent: rnd.nextInt(Swatches.accessory.length),
    );
  }

  /// Layers back to front, each with its tint (null keeps its colours).
  List<(String, Color?)> layers() => [
    ('legs', legsColor),
    ('top', topColor),
    ('skin', skinColor),
    ('base', null),
    if (hair != HairStyle.none) ('hair_${hair.name}', hairTint),
    if (face != FaceItem.none)
      (
        'face_${face.name}',
        switch (face) {
          FaceItem.sunglasses => null,
          FaceItem.beard => hairTint,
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
