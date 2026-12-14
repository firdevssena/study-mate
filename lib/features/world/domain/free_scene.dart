/// Pure rules for free (non-grid) worlds: where each level's actors are at
/// a given time, depending on its state. Space and underwater renderers
/// only draw what this returns.
library;

import 'dart:math' as math;

import '../../catalog/domain/catalog.dart';
import 'motion.dart';
import 'park.dart';

export 'park.dart' show AnimalState;
import 'world_scene.dart';

/// One drawn thing belonging to a level (a fish of a school, a planet, …).
class Actor {
  const Actor({
    required this.levelId,
    required this.index,
    required this.x,
    required this.y,
    required this.size,
    this.facing = 1,
    this.visible = true,
    this.free = false,
    this.state,
    this.k = 0,
  });

  final String levelId;

  /// Position inside a school (0 = leader).
  final int index;

  /// Normalised position and width.
  final double x, y, size;
  final double facing;
  final bool visible;

  /// Moving on its own path (built and healthy) rather than at home.
  final bool free;

  /// Park animals: what it is doing, and how far into it (0–1).
  final AnimalState? state;
  final double k;
}

class FreeSceneRules {
  const FreeSceneRules._();

  /// Performance budget: moving things on screen at once.
  static const maxMovingObjects = 30;

  /// The aquarium's fish are small and cheap to draw, so it holds more; the zoo has many herds.
  static int maxMovingFor(SceneType type) =>
      switch (type) { SceneType.underwater => 48, SceneType.park => 34, _ => maxMovingObjects };

  /// Bubbles in the water; parallax layers + shooting star in space.
  static const bubbleCount = 8;
  static const ambientMoving = {
    SceneType.space: 4,
    // The bubbles rise as one group (like a school of small fish).
    SceneType.underwater: 1,
    // Drifting clouds and fireflies (birds are ambient life now).
    SceneType.park: 2,
  };

  static const _travelling = {'pass', 'dash', 'school', 'cruise', 'crawl', 'sidestep'};

  /// A school grows with every build, up to four fish.
  static int schoolSize(int stars) => stars.clamp(1, 4);

  /// Where it rests: built-in home, or its orbit's starting point.
  static (double, double) home(Placement p) {
    final o = p.orbit;
    if (o == null) return (p.x, p.y);
    return Motion.orbit(
        cx: o.cx, cy: o.cy, rx: o.rx, ry: o.ry, period: o.period, phase: o.phase, t: 0);
  }

  /// The actors of [plot] at time [t]. With [animate] off (reduced
  /// motion, previews) everything sits still at home.
  static List<Actor> actors(PlotView plot, Placement p, double t,
      {required bool animate, FreeSceneSpec? spec}) {
    final id = plot.level.id;
    if (p.motion == 'roam') {
      final region = spec?.region(p.region);
      if (region != null) return _roam(plot, p, region, t, animate);
    }
    final (hx, hy) = home(p);
    Actor at(double x, double y, {int i = 0, double facing = -1, bool visible = true, bool free = false}) =>
        Actor(levelId: id, index: i, x: x, y: y, size: p.size, facing: facing, visible: visible, free: free);

    if (!animate) {
      // A still picture: what moves freely rests in its own depth band.
      if (_travelling.contains(p.motion) && plot.status == PlotStatus.built) {
        final (_, _, yMin, yMax) = p.zone;
        final walker = p.motion == 'crawl' || p.motion == 'sidestep';
        return [at(hx, walker ? yMin : (yMin + yMax) / 2)];
      }
      return [at(hx, hy)];
    }
    final o = p.orbit;
    if (p.motion == 'orbit' && o != null) {
      final (x, y) = Motion.orbit(
          cx: o.cx, cy: o.cy, rx: o.rx, ry: o.ry, period: o.period, phase: o.phase, t: t);
      return [at(x, y)];
    }
    if (!_travelling.contains(p.motion) || plot.status != PlotStatus.built) {
      return [at(hx, hy)];
    }

    final (xMin, xMax, yMin, yMax) = p.zone;
    switch (p.motion) {
      case 'school':
        final lead = Motion.swim(t: t, seed: p.seed, xMin: xMin, xMax: xMax, yMin: yMin, yMax: yMax);
        return [
          for (var i = 0; i < schoolSize(plot.stars); i++)
            () {
              final m = Motion.schoolMember(lead, i, t, p.seed);
              return at(m.x, m.y, i: i, facing: m.facing, free: true);
            }(),
        ];
      case 'cruise':
        final s = Motion.swim(
            t: t, seed: p.seed, xMin: xMin, xMax: xMax, yMin: yMin, yMax: yMax, pace: 0.5);
        return [at(s.x, s.y, facing: s.facing, free: true)];
      case 'crawl':
      case 'sidestep':
        final w = Motion.walk(
            t: t, xMin: xMin, xMax: xMax, y: yMin, speed: p.speed, seed: p.seed,
            hop: p.motion == 'sidestep' ? 0.004 : 0.0015);
        return [at(w.x, w.y, facing: w.facing, free: true)];
      default: // pass, dash
        final m = Motion.pass(
          t: t,
          interval: p.period,
          duration: p.duration,
          yMin: yMin,
          yMax: yMax,
          seed: p.seed,
          arc: p.motion == 'dash' ? 0.05 : 0,
          diagonal: plot.level.id.endsWith('comet'),
        );
        return [at(m.x, m.y, facing: m.facing, visible: m.visible, free: true)];
    }
  }

  /// Park animals of one kind: a small herd that roams its habitat when
  /// built; a baby in the middle while growing; asleep in the shade when
  /// wilted; nobody (just the entrance sign) while locked.
  static List<Actor> _roam(PlotView plot, Placement p, FreeRegion r, double t, bool animate) {
    Actor at(double x, double y,
            {int i = 0, double facing = -1, AnimalState? state, double k = 0, bool free = false}) =>
        Actor(levelId: plot.level.id, index: i, x: x, y: y, size: p.size,
            facing: facing, state: state, k: k, free: free);
    switch (plot.status) {
      case PlotStatus.locked:
      case PlotStatus.empty:
        return [at(p.x, p.y)];
      case PlotStatus.construction:
        return [at(r.x, r.y, state: AnimalState.idle)];
      case PlotStatus.wilted:
        return [at(r.x + r.rx * 0.55, r.y - r.ry * 0.2, state: AnimalState.sleep)];
      case PlotStatus.built:
        final n = math.min(plot.stars, p.herd).clamp(1, 8);
        if (!animate) {
          return [
            for (var i = 0; i < n; i++)
              at(r.x + (i - (n - 1) / 2) * r.rx * 0.45, r.y + (i.isOdd ? r.ry * 0.25 : 0),
                  i: i, state: AnimalState.idle),
          ];
        }
        return [
          for (var i = 0; i < n; i++)
            () {
              final pose = Roam.at(
                t: t,
                seed: p.seed + i * 131,
                region: r,
                speed: p.speed,
                sleepy: p.special == 'sleepy',
                special: p.special != null && p.special != 'sleepy',
              );
              return at(pose.x, pose.y,
                  i: i, facing: pose.facing, state: pose.state, k: pose.k, free: true);
            }(),
        ];
    }
  }

  /// Every actor of the scene at [t] (front-most last: sorted by y).
  /// In a park, roaming animals are pushed apart so none walk through
  /// each other.
  static List<Actor> allActors(WorldScene scene, double t, {required bool animate}) {
    final spec = scene.theme.freeScene;
    final all = [
      for (final plot in scene.plots)
        if (plot.level.place case final p?) ...actors(plot, p, t, animate: animate, spec: spec),
    ];
    if (scene.type == SceneType.park && spec != null) {
      // Every animal counts, locked ghosts and resting ones too; those
      // that stand still keep their spot and the walkers go round them.
      final idx = [for (var i = 0; i < all.length; i++) i];
      if (idx.length > 1) {
        final moved = Roam.separate(
          [for (final i in idx) (all[i].x, all[i].y)],
          [for (final i in idx) all[i].size * spec.width * 0.45],
          w: spec.width,
          h: spec.height,
          fixed: [for (final i in idx) !all[i].free],
        );
        for (var j = 0; j < idx.length; j++) {
          final a = all[idx[j]];
          all[idx[j]] = Actor(levelId: a.levelId, index: a.index, x: moved[j].$1, y: moved[j].$2,
              size: a.size, facing: a.facing, visible: a.visible, free: a.free, state: a.state, k: a.k);
        }
      }
    }
    return all..sort((a, b) => a.y.compareTo(b.y));
  }

  /// Actors plus ambient movers (bubbles, star layers) — kept within
  /// [maxMovingObjects].
  static int movingObjectCount(WorldScene scene) =>
      allActors(scene, 0, animate: true).length +
      (ambientMoving[scene.theme.sceneType] ?? 0);
}
