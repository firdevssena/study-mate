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

  test('the town is built freely, not rearranged by swaps', () {
    final t = theme('town');
    expect(t.freeBuild, isTrue);
    expect(LayoutRules.canRenovate(t), isFalse);
    expect(LayoutRules.startsShuffled(t), isFalse);
  });

  test('free-roaming worlds keep their own layout', () {
    for (final id in ['zoo', 'space_station', 'aquarium']) {
      final t = theme(id);
      expect(LayoutRules.canRenovate(t), isFalse, reason: id);
      final a = t.levels.first, b = t.levels.last;
      expect(LayoutRules.apply(t, {a.id: b.id, b.id: a.id}), same(t));
    }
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

  test('a shuffled layout is valid and differs by seed', () {
    final t = theme('seasons');
    expect(LayoutRules.canRenovate(t), isTrue);
    expect(LayoutRules.startsShuffled(t), isFalse);
    final a = LayoutRules.shuffled(t, math.Random(1)), b = LayoutRules.shuffled(t, math.Random(2));
    expect(a, isNot(equals(b)));
    for (final l in [a, b]) {
      final moved = LayoutRules.apply(t, l);
      expect(moved, isNot(same(t)), reason: 'a valid layout is applied');
      // Every spot still holds exactly one item.
      final spots = {for (final x in moved.levels) '${x.tile?.x},${x.tile?.y}'};
      expect(spots, hasLength({for (final x in t.levels) '${x.tile?.x},${x.tile?.y}'}.length));
    }
  });

  test('layouts survive a round trip and junk decodes to nothing', () {
    expect(LayoutRules.decode(LayoutRules.encode({'a': 'b', 'b': 'a'})), {'a': 'b', 'b': 'a'});
    expect(LayoutRules.decode('nope'), isEmpty);
    expect(LayoutRules.decode(null), isEmpty);
  });
}
