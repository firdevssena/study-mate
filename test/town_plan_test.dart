import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/world/domain/town_plan.dart';

void main() {
  final catalog = Catalog.fromJson(
    jsonDecode(File('assets/catalog/catalog.json').readAsStringSync()) as Map<String, Object?>,
  );
  final town = catalog.themeById('town')!;
  const a = TilePos(2, 3), b = TilePos(7, 7);

  test('a new plan is a meadow: unplaced buildings stay off the map', () {
    final plan = const TownPlan().place('town.house', const TilePos(6, 6));
    final t = plan.apply(town);
    expect(t.levelById('town.house')!.tile, const TilePos(6, 6));
    expect(t.levelById('town.house')!.offMap, isFalse);
    expect(t.levelById('town.bakery')!.offMap, isTrue);
    expect(t.scene!.decorations, isEmpty);
    // No roads: nobody walks or drives; no pond: no ducks.
    expect(t.ambient.where((x) => x.motion == 'path'), isEmpty);
    expect(t.ambient.where((x) => x.kind == 'duck'), isEmpty);
  });

  test('placing on another building swaps them; turning goes round four ways', () {
    var p = const TownPlan().place('town.house', a).place('town.bakery', b);
    p = p.place('town.house', b);
    expect(p.items['town.house'], (x: b.x, y: b.y, dir: 0));
    expect(p.items['town.bakery'], (x: a.x, y: a.y, dir: 0));
    p = p.turn(b);
    expect(p.apply(town).levelById('town.house')!.facing, 1);
    p = p.turn(b).turn(b).turn(b);
    expect(p.apply(town).levelById('town.house')!.facing, 0);
  });

  test('scenery, roads and ponds; buildings clear what was under them', () {
    var p = const TownPlan().putDecor('tree', a).paint(TownPlan.road, b);
    expect(p.thingAt(a), isA<DecorThing>());
    expect(p.thingAt(b), isA<GroundThing>());
    p = p.paint(TownPlan.road, b); // same paint again clears
    expect(p.thingAt(b), isNull);
    p = p.place('town.house', a);
    expect(p.decorAt(a), isNull);
    // Nothing is painted or planted over a building.
    expect(p.putDecor('rock', a).decorAt(a), isNull);
    expect(p.erase(a).items, isEmpty, reason: 'erase sends a building back to the list');
  });

  test('a long road brings traffic, a pond brings ducks', () {
    var p = const TownPlan();
    for (var x = 0; x < 6; x++) {
      p = p.paint(TownPlan.road, TilePos(x, 4));
    }
    for (final t in [const TilePos(9, 9), const TilePos(10, 9), const TilePos(9, 10)]) {
      p = p.paint(TownPlan.water, t);
    }
    final t = p.apply(town);
    expect(t.scene!.paths, isNotEmpty);
    expect(t.ambient.where((x) => x.motion == 'path' && x.path == 0), isNotEmpty);
    expect(t.scene!.region('pond'), isNotNull);
    expect(t.ambient.where((x) => x.kind == 'duck'), isNotEmpty);
  });

  test('the designed town becomes a plan with what stood there', () {
    final p = TownPlan.fromDesign(town, {'town.house', 'town.bakery'});
    expect(p.items.keys, unorderedEquals(['town.house', 'town.bakery']));
    expect(p.decor, isNotEmpty);
    expect(p.ground.values, containsAll([TownPlan.road, TownPlan.water]));
  });

  test('plans survive a round trip; junk decodes to null', () {
    final p = const TownPlan()
        .place('town.house', a)
        .turn(a)
        .putDecor('pine', b)
        .paint(TownPlan.water, const TilePos(1, 1));
    final back = TownPlan.decode(p.encode())!;
    expect(back.items, p.items);
    expect(back.decor, p.decor);
    expect(back.ground, p.ground);
    expect(TownPlan.decode('nope'), isNull);
  });
}
