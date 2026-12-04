/// Pure motion: every function takes the time (seconds) and returns a
/// position in normalised scene coordinates (0–1). Randomness comes from
/// fixed seeds, so the same scene looks the same on every run and in tests.
library;

import 'dart:math' as math;

const _tau = math.pi * 2;

/// A position plus the direction it faces (+1 right, -1 left).
typedef Pose = ({double x, double y, double facing});

/// A position that may be off stage (e.g. a comet between passes).
typedef MaybePose = ({double x, double y, double facing, bool visible});

class Motion {
  const Motion._();

  /// Point on an ellipse; [phase] 0–1 is the start angle.
  static (double, double) orbit({
    required double cx,
    required double cy,
    required double rx,
    required double ry,
    required double period,
    required double phase,
    required double t,
  }) {
    final a = _tau * (t / period + phase);
    return (cx + rx * math.cos(a), cy + ry * math.sin(a));
  }

  /// Rotation angle (radians) after [t] seconds.
  static double spin(double t, double period) => _tau * ((t / period) % 1);

  /// 0–1 heartbeat.
  static double pulse(double t, double period) =>
      0.5 + 0.5 * math.sin(_tau * t / period);

  /// Crossing the scene now and then: off stage for most of each
  /// [interval], then [duration] seconds from one edge to the other.
  /// Direction alternates every cycle; height varies per cycle by [seed].
  static MaybePose pass({
    required double t,
    required double interval,
    required double duration,
    required double yMin,
    required double yMax,
    required int seed,
    double arc = 0,
    bool diagonal = false,
  }) {
    final cycle = (t / interval).floor();
    final k = (t - cycle * interval) / duration;
    final r = math.Random(seed * 7919 + cycle);
    final y0 = yMin + (yMax - yMin) * r.nextDouble();
    final ltr = cycle.isEven;
    if (k < 0 || k > 1) return (x: ltr ? -0.3 : 1.3, y: y0, facing: ltr ? 1.0 : -1.0, visible: false);
    final x = ltr ? -0.2 + 1.4 * k : 1.2 - 1.4 * k;
    final y = diagonal
        ? yMin + (yMax - yMin) * k
        : y0 - arc * math.sin(math.pi * k) + 0.006 * math.sin(k * 14);
    return (x: x, y: y, facing: ltr ? 1.0 : -1.0, visible: true);
  }

  /// Smooth wandering inside a box: two sines per axis whose amplitudes
  /// add up to the half-size, so it never leaves the box.
  static Pose swim({
    required double t,
    required int seed,
    required double xMin,
    required double xMax,
    required double yMin,
    required double yMax,
    double pace = 1,
  }) {
    final r = math.Random(seed);
    final f1 = 0.035 + r.nextDouble() * 0.02, f2 = 0.09 + r.nextDouble() * 0.05;
    final f3 = 0.05 + r.nextDouble() * 0.03, f4 = 0.13 + r.nextDouble() * 0.05;
    final p1 = r.nextDouble() * _tau, p2 = r.nextDouble() * _tau;
    final p3 = r.nextDouble() * _tau, p4 = r.nextDouble() * _tau;
    final hx = (xMax - xMin) / 2, hy = (yMax - yMin) / 2;
    final s = t * pace;
    double x(double s) =>
        xMin + hx + hx * (0.82 * math.sin(_tau * f1 * s + p1) + 0.18 * math.sin(_tau * f2 * s + p2));
    final y = yMin + hy + hy * (0.7 * math.sin(_tau * f3 * s + p3) + 0.3 * math.sin(_tau * f4 * s + p4));
    final dx = x(s + 0.05) - x(s);
    return (x: x(s), y: y, facing: dx >= 0 ? 1.0 : -1.0);
  }

  /// Member [i] of a small school around [leader]: fixed offsets plus a
  /// gentle wobble of its own.
  static Pose schoolMember(Pose leader, int i, double t, int seed) {
    if (i == 0) return leader;
    final r = math.Random(seed * 31 + i);
    final ox = (r.nextDouble() - 0.5) * 0.12 - leader.facing * 0.035 * i;
    final oy = (r.nextDouble() - 0.5) * 0.06;
    final w = 1.2 + r.nextDouble();
    return (
      x: leader.x + ox + 0.008 * math.sin(t * w + i),
      y: leader.y + oy + 0.006 * math.cos(t * w * 1.3 + i),
      facing: leader.facing,
    );
  }

  /// Back and forth along a line (shrimp, crab).
  static Pose walk({
    required double t,
    required double xMin,
    required double xMax,
    required double y,
    required double speed,
    required int seed,
    double hop = 0,
  }) {
    final range = xMax - xMin;
    if (range <= 0 || speed <= 0) return (x: xMin, y: y, facing: 1.0);
    final start = math.Random(seed).nextDouble() * 2 * range;
    final d = (start + t * speed) % (2 * range);
    final forward = d <= range;
    final x = forward ? xMin + d : xMax - (d - range);
    final bounce = hop * (math.sin(t * 9 + seed)).abs();
    return (x: x, y: y - bounce, facing: forward ? 1.0 : -1.0);
  }

  /// Seeded points (x, y, size 0–1) for star fields, glow dots, dust.
  static List<(double, double, double)> scatter(int seed, int count) {
    final r = math.Random(seed);
    return [
      for (var i = 0; i < count; i++)
        (r.nextDouble(), r.nextDouble(), r.nextDouble()),
    ];
  }

  /// Horizontal drift of a parallax layer, wrapped to 0–1.
  static double drift(double t, double speed) => (t * speed) % 1;

  /// Rising bubble [i]: loops from the floor to the surface.
  static (double, double) bubble(int i, double t, int seed, {double speed = 0.06}) {
    final r = math.Random(seed * 101 + i);
    final x0 = 0.05 + r.nextDouble() * 0.9;
    final v = speed * (0.7 + r.nextDouble() * 0.6);
    final y = 1.02 - ((r.nextDouble() + t * v) % 1.1);
    return (x0 + 0.012 * math.sin(t * 2 + i * 1.7), y);
  }

  /// A shooting star every [interval] s, visible for 0.9 s.
  static MaybePose shootingStar(double t, int seed, {double interval = 11}) {
    final cycle = (t / interval).floor();
    final k = (t - cycle * interval) / 0.9;
    final r = math.Random(seed * 13 + cycle);
    final x0 = 0.1 + r.nextDouble() * 0.6, y0 = 0.05 + r.nextDouble() * 0.3;
    final visible = k >= 0 && k <= 1;
    return (x: x0 + 0.3 * k, y: y0 + 0.12 * k, facing: 1.0, visible: visible);
  }
}
