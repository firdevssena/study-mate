import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/world/domain/ambient.dart';
import 'package:study_mate/features/world/domain/float_motion.dart';
import 'package:study_mate/features/world/domain/free_scene.dart';
import 'package:study_mate/features/world/domain/world_scene.dart';

void main() {
  final catalog = Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync()) as Map<String, Object?>);
  final sea = catalog.themeById('aquarium')!;
  final space = catalog.themeById('space_station')!;
  final seaWorld = AmbientWorld.of(sea);
  final spaceWorld = AmbientWorld.of(space);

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
  final times = [for (var i = 0; i < 300; i++) i * 1.73];

  group('float motion', () {
    test('gliding stays inside its ellipse and never stops dead', () {
      for (var seed = 0; seed < 6; seed++) {
        for (final t in times) {
          final g = FloatMotion.glide(t: t, seed: seed, cx: 0.5, cy: 0.4, rx: 0.3, ry: 0.1);
          final dx = (g.x - 0.5) / 0.3, dy = (g.y - 0.4) / 0.1;
          expect(dx * dx + dy * dy, lessThanOrEqualTo(1.0));
        }
      }
    });

    test('a startled school bursts out, then gathers again', () {
      double spread(double? age) {
        final fish = FloatMotion.school(
            t: 40, seed: 4, n: 10, cx: 0.5, cy: 0.4, rx: 0.3, ry: 0.1, spread: 0.05, aspect: 1, tapAge: age);
        final cx = fish.map((f) => f.x).reduce((a, b) => a + b) / fish.length;
        final cy = fish.map((f) => f.y).reduce((a, b) => a + b) / fish.length;
        return fish.map((f) => math.sqrt(math.pow(f.x - cx, 2) + math.pow(f.y - cy, 2))).reduce(math.max);
      }

      final calm = spread(null);
      expect(spread(0.6), greaterThan(calm * 1.5), reason: 'scattered');
      expect(spread(6), closeTo(calm, calm * 0.1), reason: 'back together');
    });

    test('rare events come about as often as asked', () {
      int count(double every, double duration, int seed) {
        var n = 0;
        var was = false;
        for (var t = 0.0; t < 3600; t += 0.5) {
          final on = FloatMotion.rare(t, seed, every: every, duration: duration) != null;
          if (on && !was) n++;
          was = on;
        }
        return n;
      }

      for (var seed = 1; seed < 5; seed++) {
        expect(count(240, 10, seed), inInclusiveRange(14, 16), reason: 'saucer, seed $seed');
        expect(count(600, 45, seed), inInclusiveRange(5, 7), reason: 'whale, seed $seed');
      }
    });

    test('a tilted orbit passes in front and behind its centre', () {
      final zs = [for (final t in times) FloatMotion.orbit(t: t, cx: 0.5, cy: 0.5, rx: 0.2, ry: 0.05, tilt: 0.5, period: 40).z];
      expect(zs.any((z) => z > 0), isTrue);
      expect(zs.any((z) => z < 0), isTrue);
    });
  });

  group('aquarium', () {
    test('the school is one moving object of many fish, inside the middle water', () {
      final s = spec(sea, 'school');
      final r = seaWorld.region(s.region)!;
      for (final t in times) {
        final fish = AmbientRules.poseAll(s, 0, seaWorld, t, animate: true, night: false);
        expect(fish, hasLength(s.flock));
        for (final f in fish) {
          expect(r.contains(f.x, f.y, 1.4), isTrue, reason: 'at $t');
        }
      }
      final counts = AmbientRules.trim(sea.ambient, 100);
      expect(counts.first, 1, reason: 'counts as one');
    });

    test('jellyfish, ray and starfish stay in their places', () {
      for (final id in ['jellyfish', 'jellyfish_far', 'ray', 'starfish']) {
        final s = spec(sea, id);
        final r = seaWorld.region(s.region)!;
        for (var i = 0; i < s.count; i++) {
          for (final t in times) {
            final p = AmbientRules.pose(s, i, seaWorld, t, animate: true, night: false);
            expect((p.x - r.x).abs(), lessThanOrEqualTo(r.rx + 1e-9), reason: '$id at $t');
            expect(p.y, inInclusiveRange(r.y - r.ry * 1.6, r.y + r.ry + 1e-9), reason: '$id at $t');
          }
        }
      }
    });

    test('the ray buries itself now and then; a tap sends it off', () {
      final s = spec(sea, 'ray');
      final acts = {for (final t in times) AmbientRules.pose(s, 0, seaWorld, t, animate: true, night: false).act};
      expect(acts, containsAll([AmbientAct.swim, AmbientAct.rest]));
      final buriedAt = times.firstWhere(
          (t) => AmbientRules.pose(s, 0, seaWorld, t, animate: true, night: false).act == AmbientAct.rest);
      final fled = AmbientRules.pose(s, 0, seaWorld, buriedAt + 1, animate: true, night: false, taps: {'ray#0': buriedAt});
      expect(fled.act, AmbientAct.swim);
    });

    test('the clownfish goes in and out of its anemone, and hides when tapped', () {
      final s = spec(sea, 'clownfish');
      final acts = {for (final t in times) AmbientRules.pose(s, 0, seaWorld, t, animate: true, night: false).act};
      expect(acts, containsAll([AmbientAct.swim, AmbientAct.rest]));
      final out = times.firstWhere(
          (t) => AmbientRules.pose(s, 0, seaWorld, t, animate: true, night: false).act == AmbientAct.swim);
      final hid = AmbientRules.pose(s, 0, seaWorld, out + 0.5, animate: true, night: false, taps: {'clownfish#0': out});
      expect((hid.act, hid.x, hid.y), (AmbientAct.rest, s.x, s.y));
    });

    test('the seahorse holds on to seaweed, then swims to the next one', () {
      final s = spec(sea, 'seahorse');
      final at = <(double, double)>{};
      for (final t in times) {
        final p = AmbientRules.pose(s, 0, seaWorld, t, animate: true, night: false);
        if (p.act == AmbientAct.idle) at.add((p.y, (p.x * 100).roundToDouble()));
        if (p.act == AmbientAct.swim) expect(p.bubbles, isTrue);
      }
      expect(at.length, greaterThan(1), reason: 'visits more than one seaweed');
    });

    test('at night fish slow down by the rocks, jellyfish glow, the ray stays buried', () {
      final school = spec(sea, 'school');
      final fish = AmbientRules.poseAll(school, 0, seaWorld, 50, animate: true, night: true);
      for (final f in fish) {
        expect((f.x - school.x).abs(), lessThan(0.2));
        expect((f.y - school.y).abs(), lessThan(0.08));
      }
      expect(AmbientRules.pose(spec(sea, 'jellyfish'), 0, seaWorld, 5, animate: true, night: true).glow, isTrue);
      expect(AmbientRules.pose(spec(sea, 'ray'), 0, seaWorld, 5, animate: true, night: true).act, AmbientAct.sleep);
    });

    test('a full aquarium keeps every creature within the moving things', () {
      final full = build(sea, times: 9);
      expect(AmbientRules.movingObjectCount(full),
          lessThanOrEqualTo(FreeSceneRules.maxMovingFor(SceneType.underwater)));
      expect(AmbientRules.trim(sea.ambient, AmbientRules.room(full)), [for (final a in sea.ambient) a.count]);
    });
  });

  group('space', () {
    test('astronauts and the drone come with the station', () {
      bool has(WorldScene s, String kind) =>
          AmbientRules.poses(s, 1, animate: true, night: false).any((p) => p.spec.kind == kind);
      expect(has(build(space), 'astronaut'), isFalse);
      expect(has(build(space), 'satellite'), isTrue);
      final station = build(space, times: 1, only: {'space_station.module'});
      expect(has(station, 'astronaut'), isTrue);
      expect(has(station, 'drone'), isTrue);
    });

    test('astronauts float on their tether', () {
      final s = spec(space, 'astronaut');
      for (var i = 0; i < s.count; i++) {
        for (final t in times) {
          final p = AmbientRules.pose(s, i, spaceWorld, t, animate: true, night: false);
          final (ax, ay) = p.anchor!;
          expect(math.sqrt(math.pow(p.x - ax, 2) + math.pow(p.y - ay, 2)), lessThanOrEqualTo(s.reach + 1e-9));
        }
      }
    });

    test('satellites circle the station, in front for half a lap and behind for the other', () {
      final s = spec(space, 'satellite_a');
      final layers = {for (final t in times) AmbientRules.pose(s, 0, spaceWorld, t, animate: true, night: false).layer};
      expect(layers, {0, 2});
    });

    test('asteroids stay in their far belts and keep clear of planets and the station', () {
      final full = build(space, times: 1);
      for (final t in times.take(80)) {
        final obstacles = AmbientRules.obstaclesOf(full, t, animate: true);
        for (final p in AmbientRules.poses(full, t, animate: true, night: false)) {
          if (p.spec.kind != 'asteroid') continue;
          expect(p.layer, 0);
          for (final o in obstacles) {
            final d = math.sqrt(math.pow((p.x - o.x) * spaceWorld.sx, 2) + math.pow((p.y - o.y) * spaceWorld.sy, 2));
            expect(d, greaterThan((o.r + AmbientRules.radius(p, spaceWorld)) * 0.6), reason: '${p.id} at $t');
          }
        }
      }
    });

    test('a nudged asteroid takes a new course and keeps it', () {
      final s = spec(space, 'asteroids_high');
      final before = AmbientRules.pose(s, 0, spaceWorld, 100, animate: true, night: false);
      final after = AmbientRules.pose(s, 0, spaceWorld, 100, animate: true, night: false, taps: {'asteroids_high#0': 90});
      expect(after.y, isNot(closeTo(before.y, 1e-6)));
    });

    test('the saucer is a rare surprise; nobody sees it with reduced motion', () {
      final s = spec(space, 'ufo');
      final seen = [for (var t = 0.0; t < 3600; t += 1) AmbientRules.pose(s, 0, spaceWorld, t, animate: true, night: false)]
          .where((p) => p.visible)
          .length;
      expect(seen, inInclusiveRange(100, 200), reason: '~15 visits of 10 s an hour');
      expect(AmbientRules.pose(s, 0, spaceWorld, 0, animate: false, night: false).visible, isFalse);
    });

    test('on a break astronauts go in, the drone docks, satellites keep going', () {
      AmbientPose night(String id, double t) => AmbientRules.pose(spec(space, id), 0, spaceWorld, t, animate: true, night: true);
      expect(night('astronaut', 5).visible, isFalse);
      final drone = night('drone', 5);
      expect((drone.x, drone.y, drone.act), (spec(space, 'drone').x, spec(space, 'drone').y, AmbientAct.sleep));
      expect((night('satellite_a', 5).x, night('satellite_a', 5).y), isNot((night('satellite_a', 15).x, night('satellite_a', 15).y)));
      expect(night('asteroids_low', 5).act, AmbientAct.fly);
    });

    test('a full station stays within the moving things', () {
      final full = build(space, times: 9);
      expect(AmbientRules.movingObjectCount(full), lessThanOrEqualTo(FreeSceneRules.maxMovingObjects));
    });

    test('the same time gives the same sky', () {
      final s = build(space, times: 1);
      List<(double, double)> at(double t) =>
          [for (final p in AmbientRules.poses(s, t, animate: true, night: false)) (p.x, p.y)];
      expect(at(321.5), at(321.5));
    });
  });
}
