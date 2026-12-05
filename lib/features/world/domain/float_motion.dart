/// Pure building blocks for life that floats instead of walking: fish
/// gliding on soft curves, a school that keeps together, tilted orbits,
/// slow drifting and rare surprise events. Every function takes time and a
/// seed and returns where something is, so poses are cheap, repeatable and
/// testable (no state carried from frame to frame).
library;

import 'dart:math' as math;

typedef Glide = ({double x, double y, double dx, double dy});

/// A point on a tilted elliptical orbit; [z] > 0 means in front of its
/// centre (drawn over it), < 0 behind.
typedef OrbitPoint = ({double x, double y, double dx, double dy, double z});

class FloatMotion {
  const FloatMotion._();

  static (double, double, double, double) _phases(int seed) {
    final r = math.Random(seed * 7349 + 11);
    return (r.nextDouble() * 6.28, r.nextDouble() * 6.28, 0.85 + r.nextDouble() * 0.3, 0.85 + r.nextDouble() * 0.3);
  }

  /// Glides on smooth curves inside the ellipse (cx, cy, rx, ry), never
  /// in straight lines and never stopping abruptly. [pace] scales speed.
  /// Stays within the ellipse (0.68² + 0.68² < 1).
  static Glide glide({
    required double t,
    required int seed,
    required double cx,
    required double cy,
    required double rx,
    required double ry,
    double pace = 1,
  }) {
    final (p1, p2, f1, f2) = _phases(seed);
    (double, double) at(double t) {
      final u = t * pace;
      return (
        cx + rx * 0.68 * math.sin(u * 0.41 * f1 + p1) * math.cos(u * 0.17 * f2 + p2),
        cy + ry * 0.68 * math.sin(u * 0.29 * f2 + p2),
      );
    }

    final (x, y) = at(t);
    final (x2, y2) = at(t + 0.05);
    return (x: x, y: y, dx: x2 - x, dy: y2 - y);
  }

  /// Where member [j] of a school of [n] sits relative to the leader
  /// (normalised x units; y is squeezed by [aspect] = width / height).
  static (double, double) formation(int j, int n, double spread, double aspect) {
    if (j == 0) return (0, 0);
    final a = j * 2.39996; // golden angle: an even, natural-looking spread
    final d = math.sqrt(j / n) * spread;
    return (math.cos(a) * d, math.sin(a) * d * 0.6 * aspect);
  }

  /// How far a startled school is spread out [age] seconds after a tap:
  /// bursts out fast, then gathers again within ~5 s.
  static double scatter(double age) =>
      age < 0 ? 0 : (1 - math.exp(-age * 8)) * math.exp(-age * 0.9);

  /// A push that stays (an asteroid nudged onto a new course): 0 → 1.
  static double nudge(double age) => age < 0 ? 0 : 1 - math.exp(-age * 1.2);

  /// Out and back again over [duration] seconds (0 at both ends).
  static double outAndBack(double age, double duration) =>
      age < 0 || age > duration ? 0 : math.sin(math.pi * age / duration);

  /// The school as a whole: each fish follows the leader's curve a little
  /// later (so they turn together, one after another), keeps its place in
  /// the formation, wobbles a little, bursts out on a tap and is pushed off
  /// its neighbours.
  static List<Glide> school({
    required double t,
    required int seed,
    required int n,
    required double cx,
    required double cy,
    required double rx,
    required double ry,
    required double spread,
    required double aspect,
    double pace = 1,
    double? tapAge,
    double minGap = 0,
  }) {
    final burst = tapAge == null ? 0.0 : scatter(tapAge);
    final out = <Glide>[];
    for (var j = 0; j < n; j++) {
      final lag = j * 0.12;
      final g = glide(t: t - lag, seed: seed, cx: cx, cy: cy, rx: rx, ry: ry, pace: pace);
      final (ox, oy) = formation(j, n, spread, aspect);
      final wob = 0.15 * spread;
      var x = g.x + ox + math.sin(t * 1.7 + j * 1.3) * wob * 0.3;
      var y = g.y + oy + math.cos(t * 1.3 + j * 2.1) * wob * 0.2 * aspect;
      if (burst > 0) {
        final a = j == 0 ? seed.toDouble() : j * 2.39996; // outward from the formation
        x += math.cos(a) * spread * 3 * burst;
        y += math.sin(a) * spread * 3 * burst * aspect;
      }
      out.add((x: x, y: y, dx: g.dx + (burst > 0 ? math.cos(j * 2.39996 + seed) * burst * 0.01 : 0), dy: g.dy));
    }
    if (minGap <= 0) return out;
    // Separation: nobody overlaps a neighbour.
    final pts = [for (final g in out) [g.x, g.y / aspect]];
    for (var it = 0; it < 2; it++) {
      for (var i = 0; i < n; i++) {
        for (var j = i + 1; j < n; j++) {
          final dx = pts[j][0] - pts[i][0], dy = pts[j][1] - pts[i][1];
          final d = math.sqrt(dx * dx + dy * dy);
          if (d >= minGap) continue;
          final (ux, uy) = d < 1e-9 ? (1.0, 0.0) : (dx / d, dy / d);
          final push = (minGap - d) / 2;
          pts[i][0] -= ux * push;
          pts[i][1] -= uy * push;
          pts[j][0] += ux * push;
          pts[j][1] += uy * push;
        }
      }
    }
    return [
      for (var i = 0; i < n; i++) (x: pts[i][0], y: pts[i][1] * aspect, dx: out[i].dx, dy: out[i].dy),
    ];
  }

  /// A tilted ellipse: (cx, cy) centre, radii, [tilt] radians, one lap per
  /// [period] seconds starting at [phase] (0–1).
  static OrbitPoint orbit({
    required double t,
    required double cx,
    required double cy,
    required double rx,
    required double ry,
    double tilt = 0,
    double period = 30,
    double phase = 0,
  }) {
    final a = 2 * math.pi * (t / period + phase);
    final ex = math.cos(a) * rx, ey = math.sin(a) * ry;
    final vx = -math.sin(a) * rx, vy = math.cos(a) * ry;
    final c = math.cos(tilt), s = math.sin(tilt);
    return (
      x: cx + ex * c - ey * s,
      y: cy + ex * s + ey * c,
      dx: vx * c - vy * s,
      dy: vx * s + vy * c,
      z: math.sin(a),
    );
  }

  /// Rare events: one window of [duration] seconds in every [every]
  /// seconds, at a seeded moment inside it (so the gaps vary). Returns the
  /// progress 0–1 while one is happening, null otherwise.
  static double? rare(double t, int seed, {required double every, required double duration}) {
    if (t < 0 || every <= duration) return null;
    final n = (t / every).floor();
    final start = n * every + math.Random(seed * 7919 + n).nextDouble() * (every - duration);
    final k = (t - start) / duration;
    return k >= 0 && k <= 1 ? k : null;
  }

  /// Which way the [n]th rare event crosses (alternates, seeded).
  static bool rareFromLeft(double t, int seed, double every) =>
      math.Random(seed * 131 + (t / every).floor()).nextBool();
}
