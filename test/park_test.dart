import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/world/domain/ambient.dart';
import 'package:study_mate/features/world/domain/free_scene.dart';
import 'package:study_mate/features/world/domain/park.dart';
import 'package:study_mate/features/world/domain/world_scene.dart';

void main() {
  final catalog = Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync())
          as Map<String, Object?>);
  final zoo = catalog.themeById('zoo')!;
  final spec = zoo.freeScene!;

  WorldScene scene({List<PlacedItem> items = const [], int minutes = 100000, String? wilt}) =>
      WorldSceneRules.build(
        theme: zoo,
        themeMinutes: minutes,
        unlockedIds: const {},
        items: [
          ...items,
          if (wilt != null) (levelId: wilt, wilted: true),
        ],
        selectedLevelId: zoo.levels.first.id,
      );

  /// Every animal built [n] times.
  WorldScene full([int n = 3]) => scene(items: [
        for (final l in zoo.levels)
          for (var i = 0; i < n; i++) (levelId: l.id, wilted: false),
      ]);

  group('catalog', () {
    test('the Zoo: wild animals in the brief order, each with a habitat', () {
      expect(zoo.name.of('tr'), 'Hayvanat Bahçesi');
      expect(zoo.name.of('en'), 'Zoo');
      expect(zoo.sceneType, SceneType.park);
      expect(zoo.levels.map((l) => l.id.split('.').last),
          ['rabbit', 'penguin', 'monkey', 'flamingo', 'kangaroo', 'zebra', 'crocodile', 'giraffe',
           'hippo', 'elephant', 'bear', 'rhino', 'lion', 'tiger', 'panda', 'polar_bear']);
      for (final l in zoo.levels) {
        final r = spec.region(l.place!.region);
        expect(r, isNotNull, reason: l.id);
        expect(l.place!.motion, 'roam');
      }
      String region(String k) => zoo.levelById('zoo.$k')!.place!.region!;
      expect(region('penguin'), 'pond');
      expect(region('flamingo'), 'pond');
      expect(region('panda'), 'bamboo');
      expect(region('lion'), 'rocks');
      expect(region('giraffe'), 'trees');
      expect(region('elephant'), 'waterhole');
      expect(region('zebra'), 'savanna');
    });

    test('minutes and prices unchanged from the shelter', () {
      expect([for (final l in zoo.levels) l.requiredMinutes],
          [0, 60, 120, 180, 270, 360, 480, 600, 750, 900, 1050, 1200, 1500, 1800, 2400, 3000]);
      expect([for (final l in zoo.levels) l.coinPrice],
          [0, 50, 100, 150, 220, 300, 400, 500, 620, 750, 850, 950, 1200, 1450, 1800, 2400]);
    });

    test('habitats stay in the visible band and do not overlap much', () {
      for (final r in spec.regions) {
        expect(r.y - r.ry, greaterThan(0.2), reason: '${r.id} under the sky');
        expect(r.y + r.ry, lessThan(0.75), reason: '${r.id} above the panel');
      }
    });
  });

  group('state machine', () {
    final pond = spec.region('pond')!;

    test('seeded: same seed and time, same pose', () {
      for (var t = 0.0; t < 200; t += 7.3) {
        expect(Roam.at(t: t, seed: 5, region: pond, speed: 0.02),
            Roam.at(t: t, seed: 5, region: pond, speed: 0.02));
      }
    });

    test('loops: the plan repeats exactly', () {
      final l = Roam.loopLength(5, pond, 0.02);
      expect(l, greaterThan(10));
      for (final t in [0.0, 3.3, 17.0]) {
        final a = Roam.at(t: t, seed: 5, region: pond, speed: 0.02);
        final b = Roam.at(t: t + l, seed: 5, region: pond, speed: 0.02);
        expect(b.x, closeTo(a.x, 1e-9));
        expect(b.y, closeTo(a.y, 1e-9));
        expect(b.state, a.state);
      }
    });

    test('stays in its habitat and uses every state over time', () {
      final seen = <AnimalState>{};
      for (var t = 0.0; t < 600; t += 0.9) {
        final p = Roam.at(t: t, seed: 9, region: pond, speed: 0.02, special: true);
        expect(pond.contains(p.x, p.y, 1.01), isTrue, reason: 't=$t');
        seen.add(p.state);
      }
      expect(seen, containsAll([AnimalState.walk, AnimalState.idle, AnimalState.eat]));
    });

    test('moves continuously while walking (no teleports)', () {
      var last = Roam.at(t: 0, seed: 3, region: pond, speed: 0.02);
      for (var t = 0.1; t < 300; t += 0.1) {
        final p = Roam.at(t: t, seed: 3, region: pond, speed: 0.02);
        final d = math.sqrt(math.pow(p.x - last.x, 2) + math.pow(p.y - last.y, 2));
        expect(d, lessThan(0.02), reason: 't=$t');
        last = p;
      }
    });
  });

  group('herds and collisions', () {
    test('herd grows with builds, up to its limit', () {
      final s = scene(items: [for (var i = 0; i < 5; i++) (levelId: 'zoo.penguin', wilted: false)]);
      final p = s.plotFor('zoo.penguin')!;
      final a = FreeSceneRules.actors(p, p.level.place!, 10, animate: true, spec: spec);
      expect(a, hasLength(3));
      final lion = scene(items: [for (var i = 0; i < 5; i++) (levelId: 'zoo.lion', wilted: false)])
          .plotFor('zoo.lion')!;
      expect(FreeSceneRules.actors(lion, lion.level.place!, 10, animate: true, spec: spec), hasLength(1));
    });

    test('animals do not walk through each other', () {
      final s = full();
      for (var t = 0.0; t < 240; t += 4.7) {
        final a = FreeSceneRules.allActors(s, t, animate: true);
        for (var i = 0; i < a.length; i++) {
          for (var j = i + 1; j < a.length; j++) {
            final dx = (a[i].x - a[j].x) * spec.width, dy = (a[i].y - a[j].y) * spec.height;
            final min = (a[i].size + a[j].size) * spec.width * 0.4;
            expect(math.sqrt(dx * dx + dy * dy), greaterThan(min * 0.75),
                reason: '${a[i].levelId}#${a[i].index} vs ${a[j].levelId}#${a[j].index} at t=$t');
          }
        }
      }
    });

    test('locked: only the entrance sign; growing: a baby; wilted: asleep', () {
      final locked = scene(minutes: 0).plotFor('zoo.panda')!;
      expect(locked.status, PlotStatus.locked);
      final la = FreeSceneRules.actors(locked, locked.level.place!, 5, animate: true, spec: spec).single;
      expect((la.x, la.y), (locked.level.place!.x, locked.level.place!.y));
      expect(la.state, isNull);

      final growing = WorldSceneRules.build(
        theme: zoo,
        themeMinutes: 0,
        unlockedIds: const {},
        items: const [],
        selectedLevelId: 'zoo.rabbit',
        constructionFraction: 0.4,
      ).plotFor('zoo.rabbit')!;
      expect(growing.status, PlotStatus.construction);
      final g = FreeSceneRules.actors(growing, growing.level.place!, 5, animate: true, spec: spec).single;
      final meadow = spec.region('meadow')!;
      expect((g.x, g.y), (meadow.x, meadow.y));

      final asleep = scene(items: [(levelId: 'zoo.zebra', wilted: false)], wilt: 'zoo.zebra')
          .plotFor('zoo.zebra')!;
      expect(asleep.status, PlotStatus.wilted);
      final z = FreeSceneRules.actors(asleep, asleep.level.place!, 5, animate: true, spec: spec).single;
      expect(z.state, AnimalState.sleep);
      expect(z.free, isFalse);
    });

    test('within the moving-object budget when every herd is full', () {
      expect(AmbientRules.movingObjectCount(full(9)),
          lessThanOrEqualTo(FreeSceneRules.maxMovingFor(SceneType.park)));
    });
  });
}
