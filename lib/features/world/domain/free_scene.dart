/// Pure rules for free (non-grid) worlds: where each level's actors are at
/// a given time, depending on its state. Space and underwater renderers
/// only draw what this returns.
library;

import '../../catalog/domain/catalog.dart';
import 'motion.dart';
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
}

class FreeSceneRules {
  const FreeSceneRules._();

  /// Performance budget: moving things on screen at once.
  static const maxMovingObjects = 25;

  /// Bubbles in the water; parallax layers + shooting star in space.
  static const bubbleCount = 8;
  static const ambientMoving = {
    SceneType.space: 4,
    SceneType.underwater: bubbleCount,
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
  static List<Actor> actors(PlotView plot, Placement p, double t, {required bool animate}) {
    final id = plot.level.id;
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

  /// Every actor of the scene at [t] (front-most last: sorted by y).
  static List<Actor> allActors(WorldScene scene, double t, {required bool animate}) => [
        for (final plot in scene.plots)
          if (plot.level.place case final p?) ...actors(plot, p, t, animate: animate),
      ]..sort((a, b) => a.y.compareTo(b.y));

  /// Actors plus ambient movers (bubbles, star layers) — kept within
  /// [maxMovingObjects].
  static int movingObjectCount(WorldScene scene) =>
      allActors(scene, 0, animate: true).length +
      (ambientMoving[scene.theme.sceneType] ?? 0);
}
