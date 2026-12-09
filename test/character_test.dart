import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/avatar/domain/character.dart';

void main() {
  test('a character survives its code', () {
    final r = math.Random(3);
    for (var i = 0; i < 200; i++) {
      final c = Character.random(r);
      expect(Character.decode(c.encode()), c);
    }
  });

  test('bad codes are rejected, old ids map to presets', () {
    expect(Character.decode('cust:'), isNull);
    expect(Character.decode('cust:zzzzzzzz'), isNull);
    expect(Character.decode('char:robot'), isNull);
    expect(
      Character.fromAvatar('char:male_person'),
      Character.presets['char:male_person'],
    );
    expect(Character.fromAvatar('🙂'), const Character());
  });

  test('layers stack body first, accessories last, with the right tints', () {
    const c = Character(
      hair: HairStyle.bun,
      head: HeadItem.cap,
      face: FaceItem.beard,
    );
    final names = c.layers().map((l) => l.$1).toList();
    expect(names, [
      'legs',
      'top',
      'skin',
      'base',
      'hair_bun',
      'face_beard',
      'head_cap',
    ]);
    expect(c.layers()[5].$2, c.hairTint); // a beard matches the hair
    final bald = const Character(hair: HairStyle.none).layers();
    expect(bald.any((l) => l.$1.startsWith('hair_')), isFalse);
  });

  test('every layer a character can use exists in every scene', () {
    final wanted = <String>{
      'legs',
      'top',
      'skin',
      'base',
      for (final h in HairStyle.values)
        if (h != HairStyle.none) 'hair_${h.name}',
      for (final h in HeadItem.values)
        if (h != HeadItem.none) 'head_${h.name}',
      for (final f in FaceItem.values)
        if (f != FaceItem.none) 'face_${f.name}',
    };
    for (final scene in ['portrait', 'cafe', 'cabin']) {
      final j =
          jsonDecode(File('assets/wardrobe/$scene.json').readAsStringSync())
              as Map<String, Object?>;
      final seats = (j['seats']! as List).cast<Map<String, Object?>>();
      expect(seats.length, {'portrait': 1, 'cafe': 14, 'cabin': 12}[scene]);
      // The portrait shows everything; seated people may have parts fully
      // hidden by the table, but never the head.
      for (final s in seats) {
        final layers = (s['layers']! as Map).keys.toSet();
        if (scene == 'portrait') {
          expect(layers, containsAll(wanted));
        } else {
          expect(layers, containsAll(['skin', 'hair_short', 'head_cap']));
        }
        for (final l in (s['layers']! as Map).values) {
          expect(File((l as Map)['asset'] as String).existsSync(), isTrue);
        }
      }
    }
  });
}
