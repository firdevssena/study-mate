import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/world/domain/world_scene.dart';

void main() {
  final catalog = Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync())
          as Map<String, Object?>);
  final town = catalog.themeById('town')!;
  Level lv(String k) => town.levelById('town.$k')!;

  WorldScene build({
    int minutes = 0,
    Set<String> unlocked = const {},
    List<PlacedItem> items = const [],
    String selected = 'town.house',
    double? fraction,
  }) =>
      WorldSceneRules.build(
        theme: town,
        themeMinutes: minutes,
        unlockedIds: unlocked,
        items: items,
        selectedLevelId: selected,
        constructionFraction: fraction,
      );

  group('catalog scene data', () {
    test('town has a hand-made scene with every level on its own tile', () {
      final spec = town.scene!;
      expect(spec.gridW, 13);
      expect(spec.tileW, 2 * spec.tileH, reason: '2:1 isometric');
      final tiles = {for (final l in town.levels) l.tile!};
      expect(tiles, hasLength(town.levels.length));
      for (final t in tiles) {
        expect(t.x, inInclusiveRange(0, spec.gridW - 1));
        expect(t.y, inInclusiveRange(0, spec.gridH - 1));
      }
      expect(spec.decorations.where((d) => d.isGround), isNotEmpty);
      expect(town.ambient.where((a) => a.kind == 'villager'), isNotEmpty);
      expect(spec.assetPath('house'), 'assets/worlds/town/house.png');
    });

    test('objects never stand on a building plot', () {
      final plots = {for (final l in town.levels) l.tile!};
      for (final d in town.scene!.decorations.where((d) => !d.isGround)) {
        expect(plots, isNot(contains(d.at)), reason: '${d.type} at ${d.at}');
      }
    });

    test('themes without a scene get an automatic layout', () {
      final garden = catalog.themeById('seasons')!; // the only grid theme left without a hand-made scene
      expect(garden.scene, isNull);
      final scene = WorldSceneRules.build(
        theme: garden,
        themeMinutes: 0,
        unlockedIds: const {},
        items: const [],
        selectedLevelId: garden.levels.first.id,
      );
      final tiles = scene.plots.map((p) => p.tile).toSet();
      expect(tiles, hasLength(garden.levels.length));
      for (final t in tiles) {
        expect(t!.x, lessThan(scene.spec!.gridW));
        expect(t.y, lessThan(scene.spec!.gridH));
      }
    });
  });

  group('plot states', () {
    test('fresh world: first plot empty, the rest locked', () {
      final s = build();
      expect(s.plotFor('town.house')!.status, PlotStatus.empty);
      expect(s.plotFor('town.house')!.isSelected, isTrue);
      for (final p in s.plots.skip(1)) {
        expect(p.status, PlotStatus.locked, reason: p.level.id);
      }
      expect(s.builtCount, 0);
    });

    test('in the town only a choice opens a plot, never minutes alone', () {
      final s = build(minutes: lv('library').requiredMinutes,
          unlocked: {'town.park'});
      expect(s.plotFor('town.park')!.status, PlotStatus.empty);
      expect(s.plotFor('town.bakery')!.status, PlotStatus.locked);
      expect(s.plotFor('town.library')!.status, PlotStatus.locked);
    });

    test('built buildings count stars per completed session', () {
      final s = build(items: [
        (levelId: 'town.house', wilted: false),
        (levelId: 'town.house', wilted: false),
        (levelId: 'town.house', wilted: false),
      ]);
      final house = s.plotFor('town.house')!;
      expect(house.status, PlotStatus.built);
      expect(house.stars, 3);
      expect(s.builtCount, 1);
    });

    test('a building whose newest item wilted looks ruined', () {
      final s = build(minutes: 60, items: [
        (levelId: 'town.house', wilted: false),
        (levelId: 'town.bakery', wilted: true),
      ]);
      expect(s.plotFor('town.house')!.status, PlotStatus.built);
      expect(s.plotFor('town.bakery')!.status, PlotStatus.wilted);
    });

    test('construction stages follow the session progress', () {
      expect(WorldSceneRules.stageFor(0), BuildStage.foundation);
      expect(WorldSceneRules.stageFor(0.32), BuildStage.foundation);
      expect(WorldSceneRules.stageFor(0.34), BuildStage.half);
      expect(WorldSceneRules.stageFor(0.66), BuildStage.half);
      expect(WorldSceneRules.stageFor(0.67), BuildStage.full);
      expect(WorldSceneRules.stageFor(1), BuildStage.full);

      final s = build(unlocked: {'town.bakery'}, selected: 'town.bakery', fraction: 0.5);
      final bakery = s.plotFor('town.bakery')!;
      expect(bakery.status, PlotStatus.construction);
      expect(bakery.stage, BuildStage.half);
      expect(bakery.isRebuilding, isFalse);
      expect(s.plotFor('town.house')!.status, PlotStatus.empty);
    });

    test('building again over a standing (even wilted) building', () {
      final s = build(
        items: [(levelId: 'town.house', wilted: true)],
        fraction: 0.1,
      );
      final house = s.plotFor('town.house')!;
      expect(house.status, PlotStatus.construction);
      expect(house.isRebuilding, isTrue);
      expect(house.stars, 1);
    });

    test('a locked level is never shown under construction', () {
      final s = build(selected: 'town.stadium', fraction: 0.5);
      expect(s.plotFor('town.stadium')!.status, PlotStatus.locked);
    });

    test('scenes compare by content (avoids needless repaints)', () {
      expect(build(fraction: 0.1), build(fraction: 0.2));
      expect(build(fraction: 0.1), isNot(build(fraction: 0.5)));
    });
  });

  group('isometric projection and draw order', () {
    const p = IsoProjection(tileW: 128, tileH: 64, gridW: 9, gridH: 9, top: 100);

    test('2:1 diamond geometry', () {
      final (x0, y0) = p.toScene(0, 0);
      final (x1, y1) = p.toScene(1, 0);
      final (x2, y2) = p.toScene(0, 1);
      expect(x1 - x0, 64);
      expect(y1 - y0, 32);
      expect(x2 - x0, -64);
      expect(y2 - y0, 32);
      expect(p.width, 9 * 128);
      expect(p.height, 100 + 9 * 64);
    });

    test('screen → tile is the inverse of tile → screen', () {
      for (final (x, y) in [(0.0, 0.0), (3.0, 5.0), (8.0, 2.0), (4.5, 1.25)]) {
        final (sx, sy) = p.toScene(x, y);
        final (tx, ty) = p.toTile(sx, sy);
        expect(tx, closeTo(x, 1e-9));
        expect(ty, closeTo(y, 1e-9));
      }
    });

    test('things in front are drawn after things behind', () {
      final tiles = [
        for (final l in town.levels) l.tile!,
        for (final d in town.scene!.decorations.where((d) => !d.isGround)) d.at!,
      ]..sort((a, b) => WorldSceneRules.depth(a.x.toDouble(), a.y.toDouble())
          .compareTo(WorldSceneRules.depth(b.x.toDouble(), b.y.toDouble())));
      for (var i = 1; i < tiles.length; i++) {
        final (_, prevY) = p.toScene(tiles[i - 1].x.toDouble(), tiles[i - 1].y.toDouble());
        final (_, y) = p.toScene(tiles[i].x.toDouble(), tiles[i].y.toDouble());
        expect(y, greaterThanOrEqualTo(prevY));
      }
    });
  });
}
