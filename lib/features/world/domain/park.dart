/// Pure park life: each animal follows a small state machine (walk / idle /
/// eat / sleep / its special act) inside its habitat. The plan is a seeded,
/// looping list of segments, so the pose at any time is a cheap lookup and
/// the same in every run and test. Overlaps are pushed apart afterwards.
library;

import 'dart:math' as math;

import '../../catalog/domain/catalog.dart';

enum AnimalState { walk, idle, eat, sleep, special }

typedef AnimalPose = ({
  double x,
  double y,
  double facing,
  AnimalState state,

  /// 0–1 progress through the current state (for its little animation).
  double k,
});

class _Seg {
  const _Seg(this.state, this.from, this.to, this.start, this.duration, this.facing);
  final AnimalState state;
  final Pt from, to;
  final double start, duration, facing;
}

class _Plan {
  const _Plan(this.segs, this.length);
  final List<_Seg> segs;
  final double length;
}

class Roam {
  const Roam._();

  static const segments = 10;
  static final _plans = <String, _Plan>{};

  /// A random point inside [r] (kept off its very edge).
  static Pt pointIn(FreeRegion r, math.Random rnd, [double k = 0.8]) {
    final a = rnd.nextDouble() * 2 * math.pi;
    final d = math.sqrt(rnd.nextDouble()) * k;
    return (r.x + math.cos(a) * r.rx * d, r.y + math.sin(a) * r.ry * d);
  }

  static _Plan _plan(int seed, FreeRegion r, double speed, bool sleepy, bool special) {
    final key = '$seed|${r.id}|${r.x}|${r.y}|${r.rx}|${r.ry}|$speed|$sleepy|$special';
    return _plans[key] ??= () {
      final rnd = math.Random(seed);
      final home = pointIn(r, rnd);
      var at = home;
      var facing = rnd.nextBool() ? 1.0 : -1.0;
      var clock = 0.0;
      final segs = <_Seg>[];
      for (var i = 0; i < segments; i++) {
        final last = i == segments - 1;
        final roll = rnd.nextDouble();
        final state = last
            ? AnimalState.walk // the loop ends where it began
            : roll < 0.42
                ? AnimalState.walk
                : roll < 0.62
                    ? AnimalState.idle
                    : roll < 0.8
                        ? AnimalState.eat
                        : roll < (sleepy ? 0.97 : 0.9)
                            ? AnimalState.sleep
                            : (special ? AnimalState.special : AnimalState.idle);
        if (state == AnimalState.walk) {
          final to = last ? home : pointIn(r, rnd);
          final dist = math.sqrt(math.pow(to.$1 - at.$1, 2) + math.pow(to.$2 - at.$2, 2));
          final dur = math.max(1.5, dist / speed);
          if ((to.$1 - at.$1).abs() > 1e-4) facing = to.$1 > at.$1 ? 1.0 : -1.0;
          segs.add(_Seg(state, at, to, clock, dur, facing));
          at = to;
          clock += dur;
        } else {
          final dur = switch (state) {
            AnimalState.sleep => 8 + rnd.nextDouble() * 6,
            AnimalState.special => 3 + rnd.nextDouble() * 2,
            _ => 3 + rnd.nextDouble() * 5,
          };
          segs.add(_Seg(state, at, at, clock, dur, facing));
          clock += dur;
        }
      }
      return _Plan(segs, clock);
    }();
  }

  /// Where the animal is and what it does at time [t] (seconds).
  static AnimalPose at({
    required double t,
    required int seed,
    required FreeRegion region,
    required double speed,
    bool sleepy = false,
    bool special = false,
  }) {
    final plan = _plan(seed, region, speed, sleepy, special);
    final local = t % plan.length;
    for (final s in plan.segs) {
      if (local <= s.start + s.duration) {
        final k = ((local - s.start) / s.duration).clamp(0.0, 1.0);
        final e = s.state == AnimalState.walk ? _ease(k) : 0.0;
        return (
          x: s.from.$1 + (s.to.$1 - s.from.$1) * e,
          y: s.from.$2 + (s.to.$2 - s.from.$2) * e,
          facing: s.facing,
          state: s.state,
          k: k,
        );
      }
    }
    final s = plan.segs.last;
    return (x: s.to.$1, y: s.to.$2, facing: s.facing, state: s.state, k: 1.0);
  }

  /// Total length of one loop of the plan (for tests).
  static double loopLength(int seed, FreeRegion r, double speed, {bool sleepy = false, bool special = false}) =>
      _plan(seed, r, speed, sleepy, special).length;

  static double _ease(double k) => k * k * (3 - 2 * k);

  /// Pushes overlapping animals apart. Positions are normalised; [w] and
  /// [h] make distances real (scene units); [radii] are in scene units.
  /// A point marked [fixed] (standing still) is not moved by one that is
  /// walking: the walker steps the whole way round it.
  static List<Pt> separate(List<Pt> pts, List<double> radii,
      {required double w, required double h, int iterations = 4, List<bool>? fixed}) {
    final out = [for (final p in pts) (p.$1 * w, p.$2 * h)];
    for (var it = 0; it < iterations; it++) {
      for (var i = 0; i < out.length; i++) {
        for (var j = i + 1; j < out.length; j++) {
          final dx = out[j].$1 - out[i].$1, dy = out[j].$2 - out[i].$2;
          final dist = math.sqrt(dx * dx + dy * dy);
          final min = radii[i] + radii[j];
          if (dist >= min) continue;
          // Same spot: split sideways in a fixed direction.
          final (ux, uy) = dist < 1e-6 ? (1.0, 0.0) : (dx / dist, dy / dist);
          final fi = fixed?[i] ?? false, fj = fixed?[j] ?? false;
          final share = fi == fj ? (0.5, 0.5) : fi ? (0.0, 1.0) : (1.0, 0.0);
          final gap = min - dist;
          out[i] = (out[i].$1 - ux * gap * share.$1, out[i].$2 - uy * gap * share.$1);
          out[j] = (out[j].$1 + ux * gap * share.$2, out[j].$2 + uy * gap * share.$2);
        }
      }
    }
    return [for (final p in out) (p.$1 / w, p.$2 / h)];
  }
}
