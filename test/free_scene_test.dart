import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/world/domain/free_scene.dart';
import 'package:study_mate/features/world/domain/world_scene.dart';

void main() {
  final catalog = Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync())
          as Map<String, Object?>);
  final space = catalog.themeById('space_station')!;
  final sea = catalog.themeById('aquarium')!;

  WorldScene scene(StudyTheme theme, {List<PlacedItem> items = const [], int minutes = 0}) =>
      WorldSceneRules.build(
        theme: theme,
        themeMinutes: minutes,
        unlockedIds: const {},
        items: items,
        selectedLevelId: theme.levels.first.id,
      );

  /// Every level built [stars] times (the busiest a world can get).
  WorldScene allBuilt(StudyTheme theme, {int stars = 4}) => scene(theme, minutes: 100000, items: [
        for (final l in theme.levels)
          for (var i = 0; i < stars; i++) (levelId: l.id, wilted: false),
      ]);

  group('catalog', () {
    test('scene types: space, underwater, the rest isoGrid', () {
      expect(space.sceneType, SceneType.space);
      expect(sea.sceneType, SceneType.underwater);
      for (final t in catalog.themes.where((t) => t != space && t != sea && t.id != 'zoo' && t.id != 'fruit_garden' && t.id != 'countries')) {
        expect(t.sceneType, SceneType.isoGrid, reason: t.id);
        expect(t.freeScene, isNull);
      }
      expect(space.freeScene!.assetPath('saturn'), 'assets/worlds/space_station/saturn.png');
      expect(sea.freeScene!.assetDir, 'assets/worlds/aquarium');
      expect(space.ambientSound, isNotNull);
    });

    test('every free-world level has a placement inside the scene', () {
      for (final t in [space, sea]) {
        for (final l in t.levels) {
          final p = l.place;
          expect(p, isNotNull, reason: l.id);
          final (x, y) = FreeSceneRules.home(p!);
          expect(x, inInclusiveRange(0, 1), reason: l.id);
          expect(y, inInclusiveRange(0, 1), reason: l.id);
        }
      }
    });

    test('the space layout follows the brief', () {
      String motion(String k) => space.levelById('space_station.$k')!.place!.motion;
      expect(motion('module'), 'station');
      expect(motion('rocket'), 'docked');
      for (final k in ['moon', 'mars', 'saturn']) {
        expect(motion(k), 'orbit');
      }
      expect(motion('comet'), 'pass');
      expect(motion('star'), 'pulse');
      expect(motion('galaxy'), 'spin');
      // Planets at different distances.
      final radii = {
        for (final k in ['moon', 'mars', 'saturn'])
          space.levelById('space_station.$k')!.place!.orbit!.rx,
      };
      expect(radii, hasLength(3));
    });
  });

  group('actors', () {
    test('locked and not-yet-built creatures wait at home', () {
      final s = scene(sea);
      for (final plot in s.plots) {
        final a = FreeSceneRules.actors(plot, plot.level.place!, 12, animate: true);
        if (plot.level.place!.motion == 'orbit') continue;
        expect(a.single.free, isFalse, reason: plot.level.id);
        final (hx, hy) = FreeSceneRules.home(plot.level.place!);
        expect((a.single.x, a.single.y), (hx, hy));
      }
    });

    test('a built school has one fish per build, at most four', () {
      final s = scene(sea, items: [
        for (var i = 0; i < 6; i++) (levelId: 'aquarium.goldfish', wilted: false),
        (levelId: 'aquarium.tropical', wilted: false),
      ]);
      List<Actor> of(String id) {
        final p = s.plotFor(id)!;
        return FreeSceneRules.actors(p, p.level.place!, 30, animate: true);
      }

      expect(of('aquarium.goldfish'), hasLength(4));
      expect(of('aquarium.goldfish').every((a) => a.free), isTrue);
      expect(of('aquarium.tropical'), hasLength(1));
    });

    test('free swimmers stay in their depth band', () {
      final s = allBuilt(sea);
      for (final plot in s.plots) {
        final p = plot.level.place!;
        final (xMin, xMax, yMin, yMax) = p.zone;
        for (var t = 0.0; t < 300; t += 3.1) {
          for (final a in FreeSceneRules.actors(plot, p, t, animate: true)) {
            if (!a.visible || !a.free) continue;
            if (p.motion == 'school' || p.motion == 'cruise') {
              expect(a.y, inInclusiveRange(yMin - 0.05, yMax + 0.05), reason: plot.level.id);
              expect(a.x, inInclusiveRange(xMin - 0.2, xMax + 0.2), reason: plot.level.id);
            }
          }
        }
      }
    });

    test('a wilted creature hides at home instead of swimming', () {
      final s = scene(sea, items: [(levelId: 'aquarium.goldfish', wilted: true)]);
      final p = s.plotFor('aquarium.goldfish')!;
      expect(p.status, PlotStatus.wilted);
      final a = FreeSceneRules.actors(p, p.level.place!, 40, animate: true).single;
      expect(a.free, isFalse);
      expect(s.anyWilted, isTrue);
    });

    test('planets keep orbiting whatever their state', () {
      final s = scene(space);
      final moon = s.plotFor('space_station.moon')!;
      expect(moon.status, PlotStatus.locked);
      final a = FreeSceneRules.actors(moon, moon.level.place!, 0, animate: true).single;
      final b = FreeSceneRules.actors(moon, moon.level.place!, 10, animate: true).single;
      expect((a.x, a.y), isNot((b.x, b.y)));
    });

    test('with motion off everything is still and built swimmers rest in their band', () {
      final s = allBuilt(sea, stars: 1);
      for (final plot in s.plots) {
        final p = plot.level.place!;
        final at0 = FreeSceneRules.actors(plot, p, 0, animate: false);
        final at9 = FreeSceneRules.actors(plot, p, 9, animate: false);
        expect((at0.single.x, at0.single.y), (at9.single.x, at9.single.y));
        expect(at0.single.visible, isTrue);
      }
      final dolphin = s.plotFor('aquarium.dolphin')!;
      final rest = FreeSceneRules.actors(dolphin, dolphin.level.place!, 0, animate: false).single;
      expect(rest.y, lessThan(0.3), reason: 'near the surface, not on the sand');
    });

    test('the same time gives the same picture (seeded)', () {
      final s = allBuilt(sea);
      final a = FreeSceneRules.allActors(s, 42.5, animate: true).map((a) => (a.x, a.y)).toList();
      final b = FreeSceneRules.allActors(s, 42.5, animate: true).map((a) => (a.x, a.y)).toList();
      expect(a, b);
    });
  });

  test('no more than 25 moving things at once, even fully built', () {
    for (final t in [space, sea]) {
      final n = FreeSceneRules.movingObjectCount(allBuilt(t));
      expect(n, lessThanOrEqualTo(FreeSceneRules.maxMovingObjects), reason: t.id);
    }
  });
}
