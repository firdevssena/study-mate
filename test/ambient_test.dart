import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_mate/core/providers.dart';
import 'package:study_mate/features/catalog/data/catalog_repository.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/world/domain/ambient.dart';
import 'package:study_mate/features/world/domain/free_scene.dart';
import 'package:study_mate/features/world/domain/world_scene.dart';
import 'package:study_mate/features/world/presentation/world_scene_view.dart';
import 'package:study_mate/l10n/generated/app_localizations.dart';

class _Cat implements CatalogSource {
  @override
  Future<Catalog> load() async => Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync()) as Map<String, Object?>);
}

void main() {
  final catalog = Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync()) as Map<String, Object?>);
  final zoo = catalog.themeById('zoo')!;
  final town = catalog.themeById('town')!;
  final zooWorld = AmbientWorld.of(zoo);

  WorldScene build(StudyTheme theme, {int times = 0, Set<String>? only}) => WorldSceneRules.build(
        theme: theme,
        themeMinutes: 100000,
        unlockedIds: const {},
        items: [
          for (final l in theme.levels)
            if (only == null || only.contains(l.id))
              for (var i = 0; i < times; i++) (levelId: l.id, wilted: false),
        ],
        selectedLevelId: theme.levels.first.id,
      );

  AmbientSpec spec(StudyTheme t, String id) => t.ambient.firstWhere((a) => a.id == id);
  final times = [for (var i = 0; i < 400; i++) i * 1.37];

  group('catalog', () {
    test('the zoo and the town have their ambient life', () {
      expect({for (final a in zoo.ambient) a.kind},
          containsAll(['duck', 'peacock', 'squirrel', 'bird', 'butterfly', 'turtle', 'keeper']));
      expect({for (final a in town.ambient) a.kind},
          containsAll(['villager', 'dog', 'cat', 'hen', 'duck', 'bird', 'baker', 'child']));
      for (final t in [zoo, town]) {
        final w = AmbientWorld.of(t);
        for (final a in t.ambient) {
          if (a.region != null) expect(w.region(a.region), isNotNull, reason: a.id);
          if (a.motion == 'path') expect(a.path, lessThan(w.paths.length), reason: a.id);
          if (a.motion == 'sky') expect(w.perches, isNotEmpty);
        }
      }
    });
  });

  group('movement', () {
    test('roamers stay inside their region (chicks too)', () {
      for (final (t, id) in [(zoo, 'squirrel'), (town, 'hen'), (town, 'baker')]) {
        final s = spec(t, id);
        final w = AmbientWorld.of(t);
        final r = w.region(s.region)!;
        for (var i = 0; i < s.count; i++) {
          for (final tt in times) {
            final p = AmbientRules.pose(s, i, w, tt, animate: true, night: false);
            expect(r.contains(p.x, p.y, 1.0), isTrue, reason: '$id#$i at $tt');
          }
        }
      }
    });

    test('butterflies stay over the meadow', () {
      final s = spec(zoo, 'butterfly');
      final r = zooWorld.region(s.region)!;
      for (var i = 0; i < s.count; i++) {
        for (final tt in times) {
          final p = AmbientRules.pose(s, i, zooWorld, tt, animate: true, night: false);
          expect(r.contains(p.x, p.y, 1.0), isTrue);
        }
      }
    });

    double distToLine(List<Pt> line, double x, double y) {
      var best = double.infinity;
      for (var i = 1; i < line.length; i++) {
        final (ax, ay) = line[i - 1];
        final (bx, by) = line[i];
        final vx = bx - ax, vy = by - ay;
        final k = (((x - ax) * vx + (y - ay) * vy) / (vx * vx + vy * vy)).clamp(0.0, 1.0);
        best = math.min(best, math.sqrt(math.pow(ax + vx * k - x, 2) + math.pow(ay + vy * k - y, 2)));
      }
      return best;
    }

    test('path walkers never leave their path, and stop now and then', () {
      for (final (t, id) in [(zoo, 'peacock'), (zoo, 'keeper'), (town, 'dog'), (town, 'villager_a'), (town, 'child')]) {
        final s = spec(t, id);
        final w = AmbientWorld.of(t);
        final acts = <AmbientAct>{};
        for (var i = 0; i < s.count; i++) {
          for (final tt in times) {
            final p = AmbientRules.pose(s, i, w, tt, animate: true, night: false);
            expect(distToLine(w.paths[s.path], p.x, p.y), lessThan(1e-9), reason: '$id#$i at $tt');
            acts.add(p.act);
          }
        }
        expect(acts, containsAll([AmbientAct.walk, AmbientAct.idle]), reason: id);
      }
    });

    test('ducks swim in a row: same loop, one behind the other', () {
      for (final t in [zoo, town]) {
        final s = spec(t, 'duck');
        final w = AmbientWorld.of(t);
        final r = w.region(s.region)!;
        for (final tt in times.take(60)) {
          final ps = [for (var i = 0; i < s.count; i++) AmbientRules.pose(s, i, w, tt, animate: true, night: false)];
          final angles = [for (final p in ps) math.atan2((p.y - r.y) / r.ry, (p.x - r.x) / r.rx)];
          for (var i = 1; i < ps.length; i++) {
            expect(r.contains(ps[i].x, ps[i].y, 0.7), isTrue);
            // Each follower trails the one before by the same angle.
            final gap = (angles[i - 1] - angles[i]) % (2 * math.pi);
            final first = (angles[0] - angles[1]) % (2 * math.pi);
            expect(gap, closeTo(first, 1e-6));
            expect(gap, greaterThan(0));
          }
        }
      }
    });

    test('birds fly from perch to perch and sit in between', () {
      final s = spec(zoo, 'bird');
      final acts = <AmbientAct>{};
      for (final tt in times) {
        final p = AmbientRules.pose(s, 0, zooWorld, tt, animate: true, night: false);
        acts.add(p.act);
        if (p.act == AmbientAct.perch) {
          expect(zooWorld.perches.any((q) => q.x == p.x && q.y == p.y), isTrue);
        }
      }
      expect(acts, {AmbientAct.fly, AmbientAct.perch});
    });

    test('the same time gives the same picture (seeded)', () {
      final s = build(zoo, times: 1);
      List<(double, double, AmbientAct)> at(double t) =>
          [for (final p in AmbientRules.poses(s, t, animate: true, night: false)) (p.x, p.y, p.act)];
      expect(at(42.5), at(42.5));
      expect(at(42.5), isNot(at(50)));
    });

    test('reduced motion: still poses, nothing walks or flies', () {
      final s = build(town);
      List<(double, double)> at(double t) =>
          [for (final p in AmbientRules.poses(s, t, animate: false, night: false)) (p.x, p.y)];
      expect(at(0), at(77));
      for (final p in AmbientRules.poses(s, 5, animate: false, night: false)) {
        expect(p.act, isNot(anyOf(AmbientAct.walk, AmbientAct.fly, AmbientAct.swim)));
      }
    });
  });

  group('night and break', () {
    test('everyone sleeps or goes home', () {
      for (final t in [zoo, town]) {
        for (final p in AmbientRules.poses(build(t, times: 1), 33, animate: true, night: true)) {
          expect(p.act, anyOf(AmbientAct.sleep, AmbientAct.hidden), reason: p.id);
        }
      }
    });

    test('ducks tuck in on the bank, squirrels hide, birds perch, the dog goes to its kennel', () {
      AmbientPose night(StudyTheme t, String id, [int i = 0]) =>
          AmbientRules.pose(spec(t, id), i, AmbientWorld.of(t), 10, animate: true, night: true);
      final pond = zooWorld.region('pond')!;
      final duck = night(zoo, 'duck');
      expect(duck.act, AmbientAct.sleep);
      expect(pond.contains(duck.x, duck.y, 1.0), isFalse, reason: 'on the shore, not in the water');
      expect(night(zoo, 'squirrel').visible, isFalse);
      final bird = night(zoo, 'bird');
      expect(bird.act, AmbientAct.sleep);
      expect(zooWorld.perches.any((q) => q.x == bird.x && q.y == bird.y), isTrue);
      final dog = night(town, 'dog');
      expect((dog.x, dog.y, dog.act), (spec(town, 'dog').x, spec(town, 'dog').y, AmbientAct.sleep));
      expect(night(town, 'cat').act, AmbientAct.sleep);
      expect(night(town, 'villager_a').visible, isFalse);
    });

    test('night comes with the break light or late hours', () {
      expect(AmbientRules.isNight(evening: 1, now: DateTime(2026, 1, 1, 12)), isTrue);
      expect(AmbientRules.isNight(evening: 0, now: DateTime(2026, 1, 1, 23)), isTrue);
      expect(AmbientRules.isNight(evening: 0, now: DateTime(2026, 1, 1, 12)), isFalse);
    });
  });

  group('budget and space', () {
    test('a full zoo stays within the moving things; ambient life gives way first', () {
      final full = build(zoo, times: 9);
      expect(AmbientRules.movingObjectCount(full), lessThanOrEqualTo(FreeSceneRules.maxMovingFor(SceneType.park)));
      final counts = AmbientRules.trim(zoo.ambient, AmbientRules.room(full));
      expect(counts.first, spec(zoo, 'duck').count, reason: 'the front of the list stays');
      expect(counts.last, 0, reason: 'the keeper (last) goes first');
      // Every level animal is still there.
      expect(FreeSceneRules.allActors(full, 0, animate: true).where((a) => a.free).length, 25);
    });

    test('trimming takes from the end of the list', () {
      final specs = [
        const AmbientSpec(id: 'a', kind: 'a', motion: 'spot', count: 3),
        const AmbientSpec(id: 'b', kind: 'b', motion: 'spot', count: 2),
        const AmbientSpec(id: 'c', kind: 'c', motion: 'spot', count: 2),
      ];
      expect(AmbientRules.trim(specs, 10), [3, 2, 2]);
      expect(AmbientRules.trim(specs, 4), [3, 1, 0]);
      expect(AmbientRules.trim(specs, -2), [0, 0, 0]);
    });

    test('an empty zoo has all its ambient life', () {
      final empty = build(zoo);
      final total = zoo.ambient.fold<int>(0, (a, b) => a + b.count);
      expect(AmbientRules.poses(empty, 3, animate: true, night: false), hasLength(total));
    });

    test('the baker comes with the bakery', () {
      bool hasBaker(WorldScene s) =>
          AmbientRules.poses(s, 1, animate: true, night: false).any((p) => p.spec.kind == 'baker');
      expect(hasBaker(build(town)), isFalse);
      expect(hasBaker(build(town, times: 1, only: {'town.bakery'})), isTrue);
    });

    test('ambient life steps around level animals', () {
      final full = build(zoo, times: 3);
      for (final t in [0.0, 17.0, 63.0, 140.0]) {
        final obstacles = AmbientRules.obstaclesOf(full, t, animate: true);
        for (final p in AmbientRules.poses(full, t, animate: true, night: false)) {
          if (!p.visible || p.airborne || p.lift > 0) continue;
          for (final o in obstacles) {
            final d = math.sqrt(math.pow((p.x - o.x) * zooWorld.sx, 2) + math.pow((p.y - o.y) * zooWorld.sy, 2));
            // Pushed out of one may nudge into another a little.
            expect(d, greaterThan((o.r + AmbientRules.radius(p, zooWorld)) * 0.6), reason: '${p.id} at $t');
          }
        }
      }
    });

    test('nobody walks through a building in the town', () {
      final full = build(town, times: 1);
      for (final t in times.take(80)) {
        for (final p in AmbientRules.poses(full, t, animate: true, night: false)) {
          if (!p.visible || p.airborne || p.lift > 0) continue;
          for (final plot in full.plots) {
            final d = math.sqrt(math.pow(p.x - plot.tile!.x, 2) + math.pow(p.y - plot.tile!.y, 2));
            expect(d, greaterThanOrEqualTo(0.5), reason: '${p.id} at $t near ${plot.level.id}');
          }
        }
      }
    });

    test('ambient life is not a level: no plot, no stats', () {
      final ids = {for (final l in zoo.levels) l.id};
      for (final a in zoo.ambient) {
        expect(ids, isNot(contains(a.id)));
      }
      expect(build(zoo).plots, hasLength(zoo.levels.length));
    });
  });

  testWidgets('tapping an ambient creature makes it react but opens nothing', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'ui.locale': 'tr'});
    final prefs = await SharedPreferences.getInstance();
    final scene = build(zoo);
    final opened = <String>[];

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        catalogSourceProvider.overrideWithValue(_Cat()),
      ],
      child: MaterialApp(
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        home: Scaffold(
          body: WorldSceneView(
            scene: scene,
            animate: false,
            onPlotTap: (p, _) => opened.add(p.level.id),
          ),
        ),
      ),
    ));
    for (var i = 0; i < 80; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 100));
    }

    final world = tester.renderObject<RenderBox>(find
        .descendant(of: find.byType(InteractiveViewer), matching: find.byType(CustomPaint))
        .first);
    final screen = Offset.zero & tester.view.physicalSize / 3;
    final spec = zoo.freeScene!;
    final night = AmbientRules.isNight(evening: 0, now: DateTime.now());

    // A creature on screen: only a reaction.
    final creature = AmbientRules.poses(scene, 0, animate: false, night: night).firstWhere((p) {
      if (!p.visible) return false;
      final g = world.localToGlobal(Offset(p.x * spec.width, p.y * spec.height));
      return screen.deflate(40).contains(g);
    });
    final w = creature.spec.size * creature.scale * spec.width;
    await tester.tapAt(world.localToGlobal(
        Offset(creature.x * spec.width, creature.y * spec.height - creature.lift - w * 0.45)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(opened, isEmpty, reason: 'tapped ${creature.id}');

    // A level sign on screen still opens its level.
    final level = scene.plots.firstWhere((p) {
      final (x, y) = FreeSceneRules.home(p.level.place!);
      return screen.deflate(40).contains(world.localToGlobal(Offset(x * spec.width, y * spec.height)));
    });
    final (x, y) = FreeSceneRules.home(level.level.place!);
    await tester.tapAt(world.localToGlobal(Offset(x * spec.width, y * spec.height)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(opened, [level.level.id]);
  });
}
