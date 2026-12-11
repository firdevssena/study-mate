import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/world/domain/layout.dart';

void main() {
  final catalog = Catalog.fromJson(
    jsonDecode(File('assets/catalog/catalog.json').readAsStringSync()) as Map<String, Object?>,
  );
  StudyTheme theme(String id) => catalog.themes.firstWhere((t) => t.id == id);

  test('swapping twice puts things back; an empty layout is the design', () {
    var l = LayoutRules.swap(const {}, 'a', 'b');
    expect(l, {'a': 'b', 'b': 'a'});
    l = LayoutRules.swap(l, 'a', 'c');
    expect(LayoutRules.spotOf(l, 'a'), 'c');
    expect(LayoutRules.spotOf(l, 'c'), 'b');
    expect(LayoutRules.spotOf(l, 'b'), 'a');
    l = LayoutRules.swap(l, 'c', 'a');
    l = LayoutRules.swap(l, 'a', 'b');
    expect(l, isEmpty);
  });

  test('town buildings trade grid tiles and nothing else', () {
    final t = theme('town');
    final a = t.levels[0], b = t.levels[3];
    final moved = LayoutRules.apply(t, LayoutRules.swap(const {}, a.id, b.id));
    final ma = moved.levelById(a.id)!, mb = moved.levelById(b.id)!;
    expect(ma.tile, b.tile);
    expect(mb.tile, a.tile);
    expect(ma.sprite, a.sprite);
    expect(moved.levels.length, t.levels.length);
  });

  test('zoo animals move to each other\'s habitat but keep how they move', () {
    final t = theme('zoo');
    final a = t.levels.first, b = t.levels.last;
    final moved = LayoutRules.apply(t, {a.id: b.id, b.id: a.id});
    final ma = moved.levelById(a.id)!.place!;
    expect(ma.region, b.place!.region);
    expect((ma.x, ma.y), (b.place!.x, b.place!.y));
    expect(ma.size, a.place!.size);
    expect(ma.special, a.place!.special);
  });

  test('a crab cannot swim mid-water; the world tour cannot be arranged', () {
    final sea = theme('aquarium');
    final floor = sea.levels.firstWhere((l) => l.place?.motion == 'crawl');
    final swimmer = sea.levels.firstWhere((l) => l.place?.motion == 'cruise');
    expect(LayoutRules.compatible(floor, swimmer), isFalse);
    // An incompatible or broken layout is ignored as a whole.
    expect(LayoutRules.apply(sea, {floor.id: swimmer.id, swimmer.id: floor.id}), same(sea));
    expect(LayoutRules.canRenovate(theme('countries')), isFalse);
  });

  test('every new town starts in a valid layout of its own', () {
    final t = theme('town');
    expect(LayoutRules.startsShuffled(t), isTrue);
    expect(LayoutRules.startsShuffled(theme('zoo')), isFalse);
    final a = LayoutRules.shuffled(t, math.Random(1)), b = LayoutRules.shuffled(t, math.Random(2));
    expect(a, isNot(equals(b)));
    for (final l in [a, b]) {
      final moved = LayoutRules.apply(t, l);
      expect(moved, isNot(same(t)), reason: 'a valid layout is applied');
      // Every spot still holds exactly one building.
      final tiles = {for (final x in moved.levels) '${x.tile?.x},${x.tile?.y}'};
      expect(tiles, hasLength(t.levels.length));
    }
  });

  test('layouts survive a round trip and junk decodes to nothing', () {
    expect(LayoutRules.decode(LayoutRules.encode({'a': 'b', 'b': 'a'})), {'a': 'b', 'b': 'a'});
    expect(LayoutRules.decode('nope'), isEmpty);
    expect(LayoutRules.decode(null), isEmpty);
  });
}
