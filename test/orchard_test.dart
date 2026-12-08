import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/world/domain/orchard.dart';
import 'package:study_mate/features/world/domain/world_scene.dart';

void main() {
  final catalog = Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync())
          as Map<String, Object?>);
  final garden = catalog.themeById('fruit_garden')!;
  final now = DateTime(2026, 7, 10, 12);

  List<PlantedTree> plant(String fruit, int n, {DateTime? from, bool wiltLast = false}) => [
        for (var i = 0; i < n; i++)
          (
            levelId: 'fruit_garden.$fruit',
            wilted: wiltLast && i == n - 1,
            at: (from ?? now.subtract(const Duration(days: 10))).add(Duration(minutes: i)),
          ),
      ];

  WorldScene scene({int minutes = 0, String selected = 'fruit_garden.apple', double? fraction}) =>
      WorldSceneRules.build(
        theme: garden,
        themeMinutes: minutes,
        unlockedIds: const {},
        items: const [],
        selectedLevelId: selected,
        constructionFraction: fraction,
      );

  group('catalog', () {
    test('four season zones, each with its own fruits', () {
      expect(garden.sceneType, SceneType.orchard);
      String zone(String k) => garden.levelById('fruit_garden.$k')!.place!.region!;
      const zones = {
        'spring': ['apricot', 'plum', 'cherry'],
        'summer': ['peach', 'fig', 'mango', 'coconut'],
        'autumn': ['apple', 'pear', 'pomegranate'],
        'winter': ['orange', 'mandarin', 'lemon'],
      };
      for (final MapEntry(key: z, value: fruits) in zones.entries) {
        for (final k in fruits) {
          expect(zone(k), z, reason: k);
        }
      }
      expect(garden.levels, hasLength(13));
      // Zones run left to right.
      final xs = [for (final id in zones.keys) garden.freeScene!.region(id)!.x];
      expect(xs, orderedEquals([...xs]..sort()));
    });

    test('every planting spot lies inside its zone and above the panel', () {
      final spec = garden.freeScene!;
      for (final l in garden.levels) {
        final p = l.place!;
        final z = spec.region(p.region)!;
        final (cols, rows, _, _) = p.grid;
        for (var i = 0; i < cols * rows; i++) {
          final (x, y) = OrchardRules.slotAt(p, i);
          expect((x - z.x).abs(), lessThanOrEqualTo(z.rx), reason: '${l.id} #$i');
          expect(y, inInclusiveRange(0.3, 0.72), reason: '${l.id} #$i');
        }
      }
    });
  });

  group('growing and maturing', () {
    test('five growth stages follow the session', () {
      expect([for (final f in [0.0, 0.19, 0.21, 0.45, 0.65, 0.85, 1.0]) OrchardRules.stageFor(f)], [
        TreeStage.pit,
        TreeStage.pit,
        TreeStage.seed,
        TreeStage.sprout,
        TreeStage.sapling,
        TreeStage.tree,
        TreeStage.tree,
      ]);
    });

    test('trees fill out over a week (visual only)', () {
      Maturity m(Duration age) => OrchardRules.maturityFor(now.subtract(age), now);
      expect(m(const Duration(hours: 5)), Maturity.young);
      expect(m(const Duration(days: 2)), Maturity.growing);
      expect(m(const Duration(days: 4)), Maturity.full);
      expect(m(const Duration(days: 8)), Maturity.grand);
    });
  });

  group('layout', () {
    test('one session = one tree, on the next free spot of its fruit', () {
      final trees = OrchardRules.layout(scene(), plant('apple', 3), now);
      expect(trees, hasLength(3));
      expect(trees.map((t) => t.slot).toSet(), {0, 1, 2});
      expect(trees.every((t) => t.count == 1), isTrue);
    });

    test('the growing tree takes the next spot and its stage', () {
      final s = scene(fraction: 0.5);
      final trees = OrchardRules.layout(s, plant('apple', 2), now, growingFraction: 0.5);
      final growing = trees.where((t) => t.stage != null).single;
      expect(growing.slot, 2);
      expect(growing.stage, TreeStage.sprout);
    });

    test('every ten trees become one grove', () {
      final trees = OrchardRules.layout(scene(), plant('apple', 23), now);
      expect(trees.map((t) => t.count).toList()..sort(), [1, 1, 1, 10, 10]);
      expect(trees.fold<int>(0, (a, t) => a + t.count), 23);
    });

    test('a full grid squeezes the rest into its last spot; nothing is lost', () {
      final trees = OrchardRules.layout(scene(), plant('apple', 250), now);
      final apple = garden.levelById('fruit_garden.apple')!.place!;
      final (cols, rows, _, _) = apple.grid;
      expect(trees, hasLength(cols * rows));
      expect(trees.fold<int>(0, (a, t) => a + t.count), 250);
    });

    test('drawn trees stay bounded however much is planted', () {
      final all = [
        for (final l in garden.levels) ...plant(l.id.split('.').last, 400),
      ];
      expect(OrchardRules.layout(scene(minutes: 100000), all, now).length,
          lessThanOrEqualTo(OrchardRules.maxDrawn));
    });

    test('a wilted sapling is marked, the others are not', () {
      final trees = OrchardRules.layout(scene(), plant('apple', 3, wiltLast: true), now);
      expect(trees.where((t) => t.wilted).single.slot, 2);
    });
  });

  group('zones, seasons, light', () {
    test('a zone opens with its first fruit', () {
      expect(OrchardRules.openZones(scene()), {'autumn'});
      expect(OrchardRules.openZones(scene(minutes: 60)), {'autumn', 'winter'});
      expect(OrchardRules.openZones(scene(minutes: 600)),
          {'autumn', 'winter', 'spring', 'summer'});
    });

    test('seasons by month, flipped south of the equator', () {
      Season s(int month, {bool south = false}) =>
          OrchardRules.seasonFor(DateTime(2026, month, 15), southern: south);
      expect([s(1), s(4), s(7), s(10)], [Season.winter, Season.spring, Season.summer, Season.autumn]);
      expect([s(1, south: true), s(4, south: true), s(7, south: true), s(10, south: true)],
          [Season.summer, Season.autumn, Season.winter, Season.spring]);
      expect(OrchardRules.isSouthern('AU'), isTrue);
      expect(OrchardRules.isSouthern('br'), isTrue);
      expect(OrchardRules.isSouthern('TR'), isFalse);
      expect(OrchardRules.isSouthern(null), isFalse);
    });

    test('time of day', () {
      DayLight at(int h) => OrchardRules.dayLightAt(DateTime(2026, 1, 1, h));
      expect([at(7), at(13), at(18), at(23), at(3)],
          [DayLight.morning, DayLight.noon, DayLight.sunset, DayLight.sunset, DayLight.sunset]);
    });
  });
}
